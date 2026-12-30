#include "ble/read_info.h"

#include <string.h>

#include "esp_log.h"
#include "esp_mac.h"
#include "irtx/validate.h"

static const char* TAG = "ble_read_info";

esp_err_t ble_read_info_get_mac(uint8_t mac[6]) {
    if (mac == NULL) {
        ESP_LOGE(TAG, "get_mac: null mac buffer");
        return ESP_ERR_INVALID_ARG;
    }
    esp_err_t err = esp_read_mac(mac, ESP_MAC_BASE);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "get_mac: failed to read base MAC: %s", esp_err_to_name(err));
        return err;
    }
    return ESP_OK;
}

esp_err_t ble_read_info_build(uint8_t out[READ_INFO_SIZE]) {
    if (out == NULL) {
        ESP_LOGE(TAG, "build: null output buffer");
        return ESP_ERR_INVALID_ARG;
    }
    uint8_t   mac[6];
    esp_err_t err = ble_read_info_get_mac(mac);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "build: failed to obtain MAC: %s", esp_err_to_name(err));
        return err;
    }
    memset(out, 0, READ_INFO_SIZE);
    out[0] = IRTX_PROTOCOL_VERSION;
    out[1] = FIRMWARE_VERSION_MAJOR;
    out[2] = FIRMWARE_VERSION_MINOR;
    out[3] = FIRMWARE_VERSION_PATCH;
    memcpy(&out[4], mac, sizeof(mac));
    return ESP_OK;
}
