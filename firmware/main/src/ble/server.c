#include "ble/server.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ble/command.h"
#include "ble/read_info.h"
#include "ble/rx_notify.h"
#include "esp_log.h"
#include "host/ble_att.h"
#include "host/ble_hs.h"
#include "host/ble_uuid.h"
#include "host/util/util.h"
#include "irtx/queue.h"
#include "irtx/validate.h"
#include "services/gap/ble_svc_gap.h"
#include "services/gatt/ble_svc_gatt.h"

static const char* TAG = "ble_server";

static const ble_uuid128_t s_service_uuid   = PRIMARY_SERVICE_UUID;
static const ble_uuid128_t s_command_uuid   = COMMAND_CHARACTERISTICS_UUID;
static const ble_uuid128_t s_read_info_uuid = READINFO_CHARACTERISTICS_UUID;
static const ble_uuid128_t s_rx_notify_uuid = RX_NOTIFY_CHARACTERISTICS_UUID;

static int ble_server_gap_event(struct ble_gap_event* event, void* arg);

static int ble_server_gatt_access(uint16_t conn_handle, uint16_t attr_handle, struct ble_gatt_access_ctxt* ctxt, void* arg) {
    (void)attr_handle;
    (void)arg;

    if (ctxt == NULL || ctxt->chr == NULL) {
        ESP_LOGE(TAG, "gatt access: invalid context");
        return BLE_ATT_ERR_UNLIKELY;
    }

    switch (ctxt->op) {
        case BLE_GATT_ACCESS_OP_READ_CHR: {
            if (ble_uuid_cmp(ctxt->chr->uuid, &s_read_info_uuid.u) != 0) {
                ESP_LOGE(TAG, "gatt read: unexpected characteristic");
                return BLE_ATT_ERR_UNLIKELY;
            }
            uint8_t   value[READ_INFO_SIZE];
            esp_err_t err = ble_read_info_build(value);
            if (err != ESP_OK) {
                ESP_LOGE(TAG, "gatt read: failed to build device info: %s", esp_err_to_name(err));
                return BLE_ATT_ERR_UNLIKELY;
            }
            int rc = os_mbuf_append(ctxt->om, value, sizeof(value));
            if (rc != 0) {
                ESP_LOGE(TAG, "gatt read: failed to append device info: %d", rc);
                return BLE_ATT_ERR_INSUFFICIENT_RES;
            }
            ESP_LOGI(TAG, "device info read by conn_handle=%u", conn_handle);
            return 0;
        }
        case BLE_GATT_ACCESS_OP_WRITE_CHR: {
            if (ble_uuid_cmp(ctxt->chr->uuid, &s_command_uuid.u) != 0) {
                ESP_LOGE(TAG, "gatt write: unexpected characteristic");
                return BLE_ATT_ERR_UNLIKELY;
            }
            uint16_t len = OS_MBUF_PKTLEN(ctxt->om);
            if (len == 0) {
                ESP_LOGE(TAG, "gatt write: empty command write");
                return 0;
            }
            if (len > IRTX_MAX_PAYLOAD_SIZE) {
                ESP_LOGE(TAG, "gatt write: payload too large (%u bytes)", len);
                ble_command_reset();
                return 0;
            }
            uint8_t* buffer = (uint8_t*)malloc(len);
            if (buffer == NULL) {
                ESP_LOGE(TAG, "gatt write: failed to allocate %u bytes", len);
                return BLE_ATT_ERR_INSUFFICIENT_RES;
            }
            int rc = ble_hs_mbuf_to_flat(ctxt->om, buffer, len, NULL);
            if (rc != 0) {
                ESP_LOGE(TAG, "gatt write: failed to flatten mbuf: %d", rc);
                free(buffer);
                return BLE_ATT_ERR_UNLIKELY;
            }
            esp_err_t err = ble_command_handle_write(conn_handle, buffer, len);
            if (err != ESP_OK) {
                ESP_LOGE(TAG, "gatt write: command rejected: %s", esp_err_to_name(err));
            }
            free(buffer);
            return 0;
        }
        default:
            ESP_LOGE(TAG, "gatt access: unsupported operation %u", ctxt->op);
            return BLE_ATT_ERR_UNLIKELY;
    }
}

static const struct ble_gatt_svc_def s_gatt_services[] = {
    {
        .type            = BLE_GATT_SVC_TYPE_PRIMARY,
        .uuid            = &s_service_uuid.u,
        .characteristics = (struct ble_gatt_chr_def[]){
            {
                .uuid      = &s_command_uuid.u,
                .access_cb = ble_server_gatt_access,
                .flags     = BLE_GATT_CHR_F_WRITE,
            },
            {
                .uuid      = &s_read_info_uuid.u,
                .access_cb = ble_server_gatt_access,
                .flags     = BLE_GATT_CHR_F_READ,
            },
            {
                .uuid      = &s_rx_notify_uuid.u,
                .access_cb = ble_server_gatt_access,
                .flags     = BLE_GATT_CHR_F_NOTIFY,
            },
            {0},
        },
    },
    {0},
};

esp_err_t ble_server_init(void) {
#if CONFIG_BT_NIMBLE_GAP_SERVICE
    ble_svc_gap_init();
#endif
    ble_svc_gatt_init();

    int rc = ble_gatts_count_cfg(s_gatt_services);
    if (rc != 0) {
        ESP_LOGE(TAG, "failed to count GATT config: %d", rc);
        return ESP_FAIL;
    }
    rc = ble_gatts_add_svcs(s_gatt_services);
    if (rc != 0) {
        ESP_LOGE(TAG, "failed to add GATT services: %d", rc);
        return ESP_FAIL;
    }
    esp_err_t err = ble_command_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize command handler: %s", esp_err_to_name(err));
        return err;
    }
    ESP_LOGI(TAG, "GATT server initialized");
    return ESP_OK;
}

static esp_err_t ble_server_set_name(char* out_name, size_t out_size) {
    uint8_t   mac[6];
    esp_err_t err = ble_read_info_get_mac(mac);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to read MAC for device name: %s", esp_err_to_name(err));
        return err;
    }
    int written = snprintf(out_name, out_size, "remate-%02x%02x%02x%02x%02x%02x", mac[0], mac[1], mac[2], mac[3], mac[4], mac[5]);
    if (written < 0 || (size_t)written >= out_size) {
        ESP_LOGE(TAG, "failed to format device name");
        return ESP_ERR_INVALID_SIZE;
    }
    int rc = ble_svc_gap_device_name_set(out_name);
    if (rc != 0) {
        ESP_LOGE(TAG, "failed to set GAP device name: %d", rc);
        return ESP_FAIL;
    }
    return ESP_OK;
}

esp_err_t ble_server_start_advertising(void) {
    esp_err_t err = ble_rx_notify_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize IR receive notify handler: %s", esp_err_to_name(err));
        return err;
    }

    char device_name[20];
    err = ble_server_set_name(device_name, sizeof(device_name));
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "advertise: failed to prepare device name: %s", esp_err_to_name(err));
        return err;
    }

    err    = ESP_OK;
    int rc = ble_hs_util_ensure_addr(0);
    if (rc != 0) {
        ESP_LOGE(TAG, "advertise: failed to ensure BLE address: %d", rc);
        return ESP_FAIL;
    }
    uint8_t own_addr_type = 0;
    rc                    = ble_hs_id_infer_auto(0, &own_addr_type);
    if (rc != 0) {
        ESP_LOGE(TAG, "advertise: failed to infer BLE address type: %d", rc);
        return ESP_FAIL;
    }

    struct ble_hs_adv_fields fields;
    memset(&fields, 0, sizeof(fields));
    fields.flags                = BLE_HS_ADV_F_DISC_GEN | BLE_HS_ADV_F_BREDR_UNSUP;
    fields.uuids128             = &s_service_uuid;
    fields.num_uuids128         = 1;
    fields.uuids128_is_complete = 1;
    rc                          = ble_gap_adv_set_fields(&fields);
    if (rc != 0) {
        ESP_LOGE(TAG, "advertise: failed to set advertising fields: %d", rc);
        return ESP_FAIL;
    }

    struct ble_hs_adv_fields response;
    memset(&response, 0, sizeof(response));
    response.name             = (uint8_t*)device_name;
    response.name_len         = (uint8_t)strlen(device_name);
    response.name_is_complete = 1;
    rc                        = ble_gap_adv_rsp_set_fields(&response);
    if (rc != 0) {
        ESP_LOGE(TAG, "advertise: failed to set scan response fields: %d", rc);
        return ESP_FAIL;
    }

    struct ble_gap_adv_params params;
    memset(&params, 0, sizeof(params));
    params.conn_mode = BLE_GAP_CONN_MODE_UND;
    params.disc_mode = BLE_GAP_DISC_MODE_GEN;
    rc               = ble_gap_adv_start(own_addr_type, NULL, BLE_HS_FOREVER, &params, ble_server_gap_event, NULL);
    if (rc != 0) {
        ESP_LOGE(TAG, "advertise: failed to start advertising: %d", rc);
        return ESP_FAIL;
    }

    ESP_LOGI(TAG, "advertising started as %s", device_name);
    return ESP_OK;
}

static int ble_server_gap_event(struct ble_gap_event* event, void* arg) {
    (void)arg;

    if (event == NULL) {
        ESP_LOGE(TAG, "gap event: null event");
        return 0;
    }

    switch (event->type) {
        case BLE_GAP_EVENT_CONNECT:
            if (event->connect.status == 0) {
                ESP_LOGI(TAG, "connected: conn_handle=%u", event->connect.conn_handle);
                ble_rx_notify_on_connect(event->connect.conn_handle, ble_att_mtu(event->connect.conn_handle));
            } else {
                ESP_LOGE(TAG, "connection failed: status=%d", event->connect.status);
                esp_err_t err = ble_server_start_advertising();
                if (err != ESP_OK) {
                    ESP_LOGE(TAG, "failed to restart advertising: %s", esp_err_to_name(err));
                }
            }
            break;
        case BLE_GAP_EVENT_DISCONNECT:
            ESP_LOGI(TAG, "disconnected: reason=%d", event->disconnect.reason);
            ble_rx_notify_on_disconnect(event->disconnect.conn.conn_handle);
            ble_command_reset();
            {
                esp_err_t err = ble_server_start_advertising();
                if (err != ESP_OK) {
                    ESP_LOGE(TAG, "failed to restart advertising: %s", esp_err_to_name(err));
                }
            }
            break;
        case BLE_GAP_EVENT_MTU:
            ESP_LOGI(TAG, "MTU updated: conn_handle=%u mtu=%u", event->mtu.conn_handle, event->mtu.value);
            ble_rx_notify_on_mtu(event->mtu.conn_handle, event->mtu.value);
            break;
        case BLE_GAP_EVENT_SUBSCRIBE:
            ble_rx_notify_on_subscribe(event->subscribe.conn_handle, event->subscribe.attr_handle, event->subscribe.cur_notify != 0U);
            break;
        default:
            break;
    }
    return 0;
}
