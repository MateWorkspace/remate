#include "ble/rx_notify.h"

#include <inttypes.h>
#include <stdlib.h>
#include <string.h>

#include "ble/server.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "host/ble_att.h"
#include "host/ble_gatt.h"
#include "host/ble_hs.h"
#include "host/ble_hs_mbuf.h"
#include "irtx/validate.h"

#define BLE_RX_NOTIFY_RETRY_DELAY_MS 10
#define BLE_RX_NOTIFY_MAX_RETRIES    50

static const char* TAG = "ble_rx_notify";

typedef struct {
        uint16_t conn_handle;
        uint16_t value_handle;
        uint16_t mtu;
        bool     initialized;
        bool     connected;
        bool     subscribed;
} rx_notify_state_t;

static const ble_uuid128_t s_service_uuid = PRIMARY_SERVICE_UUID;
static const ble_uuid128_t s_rx_uuid      = RX_NOTIFY_CHARACTERISTICS_UUID;

static portMUX_TYPE      s_lock  = portMUX_INITIALIZER_UNLOCKED;
static rx_notify_state_t s_state = {
    .conn_handle  = 0xFFFFU,
    .value_handle = 0U,
    .mtu          = BLE_ATT_MTU_DFLT,
};

esp_err_t ble_rx_notify_init(void) {
    portENTER_CRITICAL(&s_lock);
    bool initialized = s_state.initialized;
    portEXIT_CRITICAL(&s_lock);
    if (initialized) {
        return ESP_OK;
    }

    uint16_t value_handle = 0U;
    int      rc           = ble_gatts_find_chr(&s_service_uuid.u, &s_rx_uuid.u, NULL, &value_handle);
    if (rc != 0) {
        ESP_LOGE(TAG, "failed to find IR receive characteristic: rc=%d", rc);
        return ESP_ERR_NOT_FOUND;
    }

    portENTER_CRITICAL(&s_lock);
    s_state.value_handle = value_handle;
    s_state.conn_handle  = 0xFFFFU;
    s_state.mtu          = BLE_ATT_MTU_DFLT;
    s_state.initialized  = true;
    s_state.connected    = false;
    s_state.subscribed   = false;
    portEXIT_CRITICAL(&s_lock);

    ESP_LOGI(TAG, "IR receive characteristic initialized at value handle %u", value_handle);
    return ESP_OK;
}

void ble_rx_notify_on_connect(uint16_t conn_handle, uint16_t mtu) {
    if (mtu < BLE_ATT_MTU_DFLT) {
        mtu = BLE_ATT_MTU_DFLT;
    }
    portENTER_CRITICAL(&s_lock);
    s_state.conn_handle = conn_handle;
    s_state.mtu         = mtu;
    s_state.connected   = true;
    s_state.subscribed  = false;
    portEXIT_CRITICAL(&s_lock);
}

void ble_rx_notify_on_disconnect(uint16_t conn_handle) {
    bool was_subscribed = false;
    portENTER_CRITICAL(&s_lock);
    if (s_state.conn_handle == conn_handle) {
        was_subscribed      = s_state.subscribed;
        s_state.conn_handle = 0xFFFFU;
        s_state.mtu         = BLE_ATT_MTU_DFLT;
        s_state.connected   = false;
        s_state.subscribed  = false;
    }
    portEXIT_CRITICAL(&s_lock);
    if (was_subscribed) {
        ESP_LOGI(TAG, "IR receive notifications cleared on disconnect");
    }
}

void ble_rx_notify_on_mtu(uint16_t conn_handle, uint16_t mtu) {
    if (mtu < BLE_ATT_MTU_DFLT) {
        mtu = BLE_ATT_MTU_DFLT;
    }
    bool updated = false;
    portENTER_CRITICAL(&s_lock);
    if (s_state.connected && s_state.conn_handle == conn_handle) {
        s_state.mtu = mtu;
        updated     = true;
    }
    portEXIT_CRITICAL(&s_lock);
    if (updated) {
        ESP_LOGI(TAG, "IR receive notify MTU is %u bytes (payload %u bytes)", mtu, mtu - 3U);
    }
}

void ble_rx_notify_on_subscribe(uint16_t conn_handle, uint16_t attr_handle, bool notify_enabled) {
    bool matched = false;
    portENTER_CRITICAL(&s_lock);
    if (s_state.connected && s_state.conn_handle == conn_handle && s_state.value_handle == attr_handle) {
        s_state.subscribed = notify_enabled;
        matched            = true;
    }
    portEXIT_CRITICAL(&s_lock);
    if (matched) {
        ESP_LOGI(TAG, "IR receive notifications %s", notify_enabled ? "enabled" : "disabled");
    }
}

bool ble_rx_notify_is_ready(void) {
    portENTER_CRITICAL(&s_lock);
    bool ready = s_state.initialized && s_state.connected && s_state.subscribed && s_state.value_handle != 0U;
    portEXIT_CRITICAL(&s_lock);
    return ready;
}

static bool ble_rx_notify_is_ready_for(uint16_t conn_handle, uint16_t value_handle) {
    portENTER_CRITICAL(&s_lock);
    bool ready = s_state.initialized && s_state.connected && s_state.subscribed && s_state.conn_handle == conn_handle && s_state.value_handle == value_handle;
    portEXIT_CRITICAL(&s_lock);
    return ready;
}

static esp_err_t ble_rx_notify_send_flat(uint16_t conn_handle, uint16_t value_handle, const uint8_t* data, size_t len) {
    for (int attempt = 0; attempt <= BLE_RX_NOTIFY_MAX_RETRIES; attempt++) {
        if (!ble_rx_notify_is_ready_for(conn_handle, value_handle)) {
            ESP_LOGE(TAG, "notification aborted: connection or subscription no longer active");
            return ESP_ERR_INVALID_STATE;
        }

        struct os_mbuf* om = ble_hs_mbuf_from_flat(data, (uint16_t)len);
        if (om != NULL) {
            int rc = ble_gatts_notify_custom(conn_handle, value_handle, om);
            if (rc == 0) {
                return ESP_OK;
            }
            if (rc != BLE_HS_ENOMEM && rc != BLE_HS_EBUSY) {
                ESP_LOGE(TAG, "notification failed: rc=%d", rc);
                return ESP_FAIL;
            }
        }

        if (attempt < BLE_RX_NOTIFY_MAX_RETRIES) {
            vTaskDelay(pdMS_TO_TICKS(BLE_RX_NOTIFY_RETRY_DELAY_MS));
        }
    }

    ESP_LOGE(TAG, "notification timed out after %d retries (len=%u)", BLE_RX_NOTIFY_MAX_RETRIES, (unsigned)len);
    return ESP_ERR_TIMEOUT;
}

esp_err_t ble_rx_notify_send(const uint32_t* pulses, size_t pulse_count) {
    if (pulses == NULL || pulse_count == 0U) {
        ESP_LOGE(TAG, "send: invalid waveform argument");
        return ESP_ERR_INVALID_ARG;
    }
    if (pulse_count > IRTX_MAX_PULSES) {
        ESP_LOGE(TAG, "send: pulse count %u exceeds limit %d", (unsigned)pulse_count, IRTX_MAX_PULSES);
        return ESP_ERR_INVALID_SIZE;
    }
    for (size_t i = 0; i < pulse_count; i++) {
        if (pulses[i] == 0U) {
            ESP_LOGE(TAG, "send: pulse %u has zero duration", (unsigned)i);
            return ESP_ERR_INVALID_ARG;
        }
    }

    portENTER_CRITICAL(&s_lock);
    bool     ready        = s_state.initialized && s_state.connected && s_state.subscribed && s_state.value_handle != 0U;
    uint16_t conn_handle  = s_state.conn_handle;
    uint16_t value_handle = s_state.value_handle;
    uint16_t mtu          = s_state.mtu;
    portEXIT_CRITICAL(&s_lock);
    if (!ready) {
        ESP_LOGE(TAG, "send: no subscribed BLE client");
        return ESP_ERR_INVALID_STATE;
    }

    uint32_t max_payload = (mtu > 3U) ? (uint32_t)(mtu - 3U) : 20U;
    if (max_payload < 20U) {
        max_payload = 20U;
    }
    uint16_t chunk_size  = (uint16_t)(max_payload > 0xFFFFU ? 0xFFFFU : max_payload);
    uint32_t total_size  = (uint32_t)(pulse_count * sizeof(uint32_t));
    uint32_t chunk_count = (total_size + chunk_size - 1U) / chunk_size;
    if (chunk_count == 0U || chunk_count > 0xFFFFU) {
        ESP_LOGE(TAG, "send: invalid chunk count %" PRIu32, chunk_count);
        return ESP_ERR_INVALID_SIZE;
    }

    // ESP32 is little-endian, so the pulse array bytes already match the
    // little-endian wire format of each uint32 pulse duration.
    uint32_t crc = irtx_crc32((const uint8_t*)pulses, total_size);

    uint8_t header[IRTX_HEADER_SIZE] = {
        0x52,
        0x4D,
        IRTX_PROTOCOL_VERSION,
        IRTX_COMMAND_TYPE_WAVEFORM,
        (uint8_t)(chunk_count & 0xFFU),
        (uint8_t)((chunk_count >> 8) & 0xFFU),
        (uint8_t)(chunk_size & 0xFFU),
        (uint8_t)((chunk_size >> 8) & 0xFFU),
        (uint8_t)(total_size & 0xFFU),
        (uint8_t)((total_size >> 8) & 0xFFU),
        (uint8_t)((total_size >> 16) & 0xFFU),
        (uint8_t)((total_size >> 24) & 0xFFU),
        (uint8_t)(crc & 0xFFU),
        (uint8_t)((crc >> 8) & 0xFFU),
        (uint8_t)((crc >> 16) & 0xFFU),
        (uint8_t)((crc >> 24) & 0xFFU),
    };

    esp_err_t err = ble_rx_notify_send_flat(conn_handle, value_handle, header, sizeof(header));
    if (err != ESP_OK) {
        return err;
    }

    uint8_t* chunk = (uint8_t*)malloc(chunk_size);
    if (chunk == NULL) {
        ESP_LOGE(TAG, "send: failed to allocate %u-byte chunk buffer", (unsigned)chunk_size);
        return ESP_ERR_NO_MEM;
    }

    for (uint32_t chunk_index = 0; chunk_index < chunk_count; chunk_index++) {
        uint32_t offset = chunk_index * chunk_size;
        uint32_t len    = total_size - offset;
        if (len > chunk_size) {
            len = chunk_size;
        }
        for (uint32_t i = 0; i < len; i++) {
            uint32_t byte_offset = offset + i;
            uint32_t pulse       = pulses[byte_offset / sizeof(uint32_t)];
            uint8_t  shift       = (uint8_t)((byte_offset % sizeof(uint32_t)) * 8U);
            chunk[i]             = (uint8_t)((pulse >> shift) & 0xFFU);
        }

        err = ble_rx_notify_send_flat(conn_handle, value_handle, chunk, len);
        if (err != ESP_OK) {
            free(chunk);
            return err;
        }
    }

    free(chunk);
    ESP_LOGI(TAG, "notified %u pulses in %" PRIu32 " chunks of up to %u bytes", (unsigned)pulse_count, chunk_count, chunk_size);
    return ESP_OK;
}
