#pragma once

#include <stdint.h>

#include "esp_err.h"
#include "host/ble_uuid.h"

#define READINFO_CHARACTERISTICS_UUID \
    BLE_UUID128_INIT(0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x80, 0x6c, 0x42, 0x65, 0x74, 0x61, 0x6d, 0x65, 0x72)

#define FIRMWARE_VERSION_MAJOR 1
#define FIRMWARE_VERSION_MINOR 0
#define FIRMWARE_VERSION_PATCH 0
#define READ_INFO_SIZE         10

esp_err_t ble_read_info_get_mac(uint8_t mac[6]);
esp_err_t ble_read_info_build(uint8_t out[READ_INFO_SIZE]);
