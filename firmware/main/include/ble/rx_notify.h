#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "esp_err.h"
#include "host/ble_uuid.h"

#define RX_NOTIFY_CHARACTERISTICS_UUID \
    BLE_UUID128_INIT(0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x80, 0x6c, 0x42, 0x65, 0x74, 0x61, 0x6d, 0x65, 0x72)

esp_err_t ble_rx_notify_init(void);
void      ble_rx_notify_on_connect(uint16_t conn_handle, uint16_t mtu);
void      ble_rx_notify_on_disconnect(uint16_t conn_handle);
void      ble_rx_notify_on_mtu(uint16_t conn_handle, uint16_t mtu);
void      ble_rx_notify_on_subscribe(uint16_t conn_handle, uint16_t attr_handle, bool notify_enabled);

bool      ble_rx_notify_is_ready(void);
esp_err_t ble_rx_notify_send(const uint32_t* pulses, size_t pulse_count);
