#pragma once

#include "esp_err.h"

#define RECEIVE_PIN     6
#define RECEIVE_LED_PIN 5

// ESP32-C3 shares one RMT group clock/resolution between TX and RX.
// Initialize IRRX before IRTX so the group resolution ends up at 20 MHz:
// the RX divider is 200 (100 kHz, 10 us ticks) and the TX divider is 20 (1 MHz).
#define IRRX_RESOLUTION_HZ    100000U
#define IRRX_TICK_US          (1000000U / IRRX_RESOLUTION_HZ)
#define IRRX_IDLE_TIMEOUT_US  230000U
#define IRRX_GLITCH_FILTER_NS 2000U

#define IRRX_LED_ACTIVE_LEVEL 1
#define IRRX_LED_PULSE_MS     80

esp_err_t irrx_handler_init(void);
void      irrx_handler_deinit(void);
void      irrx_handler_indicate_frame(void);
esp_err_t irrx_handler_recover(void);
