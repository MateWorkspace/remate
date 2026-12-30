#pragma once

#include "esp_err.h"
#include "irtx/validate.h"

#define TRANSMIT_PIN 4

esp_err_t irtx_transmit_init(void);
esp_err_t irtx_transmit(const irtx_transfer_t* transfer);
void      irtx_transmit_deinit(void);
