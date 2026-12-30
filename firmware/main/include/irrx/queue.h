#pragma once

#include <stdbool.h>
#include <stdint.h>

#include "driver/rmt_types.h"
#include "esp_err.h"
#include "freertos/FreeRTOS.h"

#define IRRX_BLOCK_SYMBOLS 64

typedef struct {
        rmt_symbol_word_t symbols[IRRX_BLOCK_SYMBOLS];
        uint16_t          count;
        bool              is_last;
        bool              overflow;
} irrx_block_t;

esp_err_t irrx_queue_init(void);
void      irrx_queue_deinit(void);
bool      irrx_queue_send_from_isr(const irrx_block_t* block, BaseType_t* higher_priority_task_woken);
esp_err_t irrx_queue_receive(irrx_block_t* out_block, TickType_t timeout);
void      irrx_queue_clear(void);
