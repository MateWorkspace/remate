#pragma once

#include <stdint.h>

#include "esp_err.h"
#include "freertos/FreeRTOS.h"
#include "irtx/validate.h"

esp_err_t irtx_queue_init(void);
void      irtx_queue_deinit(void);
esp_err_t irtx_queue_enqueue(const irtx_transfer_t* transfer);
esp_err_t irtx_queue_receive(irtx_transfer_t* out_transfer, TickType_t timeout);
void      irtx_transfer_free(irtx_transfer_t* transfer);
void      irtx_queue_clear(void);
