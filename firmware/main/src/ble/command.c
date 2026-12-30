#include "ble/command.h"

#include <string.h>

#include "esp_log.h"
#include "esp_timer.h"
#include "host/ble_att.h"
#include "irtx/queue.h"
#include "irtx/validate.h"

#define COMMAND_TIMEOUT_US 2000000LL

static const char* TAG = "ble_command";

typedef struct {
        bool          active;
        irtx_header_t header;
        uint8_t       header_bytes[IRTX_HEADER_SIZE];
        uint8_t       payload[IRTX_MAX_PAYLOAD_SIZE];
        size_t        received_size;
        uint16_t      received_chunks;
        int64_t       last_write_us;
} command_state_t;

static command_state_t s_state;

void ble_command_reset(void) {
    s_state.active          = false;
    s_state.received_size   = 0;
    s_state.received_chunks = 0;
    s_state.last_write_us   = 0;
    memset(&s_state.header, 0, sizeof(s_state.header));
    memset(s_state.header_bytes, 0, sizeof(s_state.header_bytes));
}

esp_err_t ble_command_init(void) {
    memset(&s_state, 0, sizeof(s_state));
    ESP_LOGI(TAG, "command characteristic initialized");
    return ESP_OK;
}

esp_err_t ble_command_handle_write(uint16_t conn_handle, const uint8_t* data, size_t len) {
    if (data == NULL || len == 0) {
        ESP_LOGE(TAG, "write: empty write payload");
        ble_command_reset();
        return ESP_ERR_INVALID_ARG;
    }

    int64_t now_us = esp_timer_get_time();
    if (s_state.active && (now_us - s_state.last_write_us) > COMMAND_TIMEOUT_US) {
        ESP_LOGE(TAG, "write: transfer timed out after 2 seconds");
        ble_command_reset();
    }

    if (len == IRTX_HEADER_SIZE && data[0] == 0x52 && data[1] == 0x4D) {
        uint16_t      mtu               = ble_att_mtu(conn_handle);
        uint16_t      max_write_payload = (mtu > 3U) ? (uint16_t)(mtu - 3U) : 20U;
        irtx_header_t header;
        esp_err_t     err = irtx_parse_header(data, len, max_write_payload, &header);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "write: invalid header: %s", esp_err_to_name(err));
            ble_command_reset();
            return err;
        }

        if (s_state.active) {
            ESP_LOGI(TAG, "write: discarding incomplete transfer for new header");
        }
        ble_command_reset();
        s_state.active = true;
        s_state.header = header;
        memcpy(s_state.header_bytes, data, sizeof(s_state.header_bytes));
        s_state.last_write_us = now_us;
        ESP_LOGI(TAG, "accepted header: chunks=%u chunk_size=%u total_size=%u checksum=0x%08x", header.chunk_count, header.chunk_size, header.total_size, header.checksum);
        return ESP_OK;
    }

    if (!s_state.active) {
        ESP_LOGE(TAG, "write: chunk received with no active transfer");
        return ESP_ERR_INVALID_STATE;
    }

    uint16_t chunk_index = s_state.received_chunks;
    size_t   expected_len;
    if (chunk_index < (uint16_t)(s_state.header.chunk_count - 1U)) {
        expected_len = s_state.header.chunk_size;
    } else {
        expected_len = (size_t)(s_state.header.total_size - (uint32_t)(s_state.header.chunk_count - 1U) * s_state.header.chunk_size);
    }
    if (len != expected_len) {
        ESP_LOGE(TAG, "write: chunk %u has length %u, expected %u", chunk_index, (unsigned)len, (unsigned)expected_len);
        ble_command_reset();
        return ESP_ERR_INVALID_SIZE;
    }
    if (s_state.received_size + len > sizeof(s_state.payload)) {
        ESP_LOGE(TAG, "write: payload overflow");
        ble_command_reset();
        return ESP_ERR_INVALID_SIZE;
    }

    memcpy(&s_state.payload[s_state.received_size], data, len);
    s_state.received_size += len;
    s_state.received_chunks++;
    s_state.last_write_us = now_us;
    ESP_LOGI(TAG, "accepted chunk %u/%u (%u bytes)", chunk_index + 1U, s_state.header.chunk_count, (unsigned)len);

    if (s_state.received_chunks < s_state.header.chunk_count) {
        return ESP_OK;
    }

    if (s_state.received_size != s_state.header.total_size) {
        ESP_LOGE(TAG, "write: received %u bytes, expected %u", (unsigned)s_state.received_size, s_state.header.total_size);
        ble_command_reset();
        return ESP_ERR_INVALID_SIZE;
    }

    irtx_transfer_t transfer = {
        .payload      = s_state.payload,
        .payload_size = s_state.received_size,
    };
    memcpy(transfer.header, s_state.header_bytes, sizeof(transfer.header));
    esp_err_t err = irtx_queue_enqueue(&transfer);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "write: failed to enqueue transfer: %s", esp_err_to_name(err));
        ble_command_reset();
        return err;
    }

    ESP_LOGI(TAG, "transfer complete and queued");
    ble_command_reset();
    return ESP_OK;
}
