#pragma once

#include <stddef.h>
#include <stdint.h>

#include "esp_err.h"
#include "host/ble_uuid.h"

#define COMMAND_CHARACTERISTICS_UUID \
    BLE_UUID128_INIT(0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x80, 0x6c, 0x42, 0x65, 0x74, 0x61, 0x6d, 0x65, 0x72)

esp_err_t ble_command_init(void);
void      ble_command_reset(void);
esp_err_t ble_command_handle_write(uint16_t conn_handle, const uint8_t* data, size_t len);
