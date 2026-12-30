#include "irtx/transmit.h"

#include <stdlib.h>
#include <string.h>

#include "driver/rmt_encoder.h"
#include "driver/rmt_tx.h"
#include "esp_log.h"

#define IRTX_RESOLUTION_HZ       1000000
#define IRTX_CARRIER_HZ          38000
#define IRTX_CARRIER_DUTY        0.33f
#define IRTX_RMT_MAX_DURATION_US 32767U
#define IRTX_MAX_SYMBOLS         65535U

static const char* TAG = "irtx_transmit";

static rmt_channel_handle_t s_tx_channel   = NULL;
static rmt_encoder_handle_t s_copy_encoder = NULL;

static uint32_t read_u32_le(const uint8_t* data) {
    return (uint32_t)data[0] | ((uint32_t)data[1] << 8) | ((uint32_t)data[2] << 16) | ((uint32_t)data[3] << 24);
}

esp_err_t irtx_transmit_init(void) {
    if (s_tx_channel != NULL || s_copy_encoder != NULL) {
        ESP_LOGW(TAG, "transmit already initialized");
        return ESP_OK;
    }

    rmt_tx_channel_config_t tx_config = {
        .gpio_num          = TRANSMIT_PIN,
        .clk_src           = RMT_CLK_SRC_DEFAULT,
        .resolution_hz     = IRTX_RESOLUTION_HZ,
        .mem_block_symbols = 64,
        .trans_queue_depth = 4,
    };
    esp_err_t err = rmt_new_tx_channel(&tx_config, &s_tx_channel);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to create RMT TX channel: %s", esp_err_to_name(err));
        s_tx_channel = NULL;
        return err;
    }

    rmt_carrier_config_t carrier_config = {
        .duty_cycle   = IRTX_CARRIER_DUTY,
        .frequency_hz = IRTX_CARRIER_HZ,
    };
    err = rmt_apply_carrier(s_tx_channel, &carrier_config);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to apply RMT carrier: %s", esp_err_to_name(err));
        rmt_del_channel(s_tx_channel);
        s_tx_channel = NULL;
        return err;
    }

    rmt_copy_encoder_config_t encoder_config;
    err = rmt_new_copy_encoder(&encoder_config, &s_copy_encoder);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to create RMT copy encoder: %s", esp_err_to_name(err));
        rmt_del_channel(s_tx_channel);
        s_tx_channel   = NULL;
        s_copy_encoder = NULL;
        return err;
    }

    err = rmt_enable(s_tx_channel);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to enable RMT TX channel: %s", esp_err_to_name(err));
        rmt_del_encoder(s_copy_encoder);
        rmt_del_channel(s_tx_channel);
        s_copy_encoder = NULL;
        s_tx_channel   = NULL;
        return err;
    }

    ESP_LOGI(TAG, "RMT TX initialized on GPIO%d", TRANSMIT_PIN);
    return ESP_OK;
}

void irtx_transmit_deinit(void) {
    if (s_tx_channel != NULL) {
        rmt_disable(s_tx_channel);
    }
    if (s_copy_encoder != NULL) {
        rmt_del_encoder(s_copy_encoder);
        s_copy_encoder = NULL;
    }
    if (s_tx_channel != NULL) {
        rmt_del_channel(s_tx_channel);
        s_tx_channel = NULL;
    }
}

esp_err_t irtx_transmit(const irtx_transfer_t* transfer) {
    if (s_tx_channel == NULL || s_copy_encoder == NULL) {
        ESP_LOGE(TAG, "transmit: RMT TX not initialized");
        return ESP_ERR_INVALID_STATE;
    }
    esp_err_t err = irtx_validate_transfer(transfer);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "transmit: invalid transfer: %s", esp_err_to_name(err));
        return err;
    }

    size_t   pulse_count       = transfer->payload_size / 4U;
    uint64_t total_duration_us = 0;
    size_t   segment_count     = 0;
    for (size_t i = 0; i < pulse_count; i++) {
        uint32_t duration = read_u32_le(&transfer->payload[i * 4U]);
        if (duration == 0) {
            ESP_LOGE(TAG, "transmit: pulse %u has zero duration", (unsigned)i);
            return ESP_ERR_INVALID_ARG;
        }
        total_duration_us += duration;
        segment_count += ((uint64_t)duration + IRTX_RMT_MAX_DURATION_US - 1U) / IRTX_RMT_MAX_DURATION_US;
    }
    if (segment_count == 0) {
        ESP_LOGE(TAG, "transmit: no segments to transmit");
        return ESP_ERR_INVALID_ARG;
    }
    size_t symbol_count = (segment_count + 1U) / 2U;
    if (symbol_count > IRTX_MAX_SYMBOLS) {
        ESP_LOGE(TAG, "transmit: symbol count %u exceeds limit %u", (unsigned)symbol_count, IRTX_MAX_SYMBOLS);
        return ESP_ERR_INVALID_SIZE;
    }

    rmt_symbol_word_t* symbols = (rmt_symbol_word_t*)calloc(symbol_count, sizeof(rmt_symbol_word_t));
    if (symbols == NULL) {
        ESP_LOGE(TAG, "transmit: failed to allocate %u symbols", (unsigned)symbol_count);
        return ESP_ERR_NO_MEM;
    }

    size_t symbol_index = 0;
    int    slot         = 0;
    for (size_t i = 0; i < pulse_count; i++) {
        uint32_t remaining = read_u32_le(&transfer->payload[i * 4U]);
        uint16_t level     = ((i % 2U) == 0U) ? 1U : 0U;
        while (remaining > 0U) {
            uint16_t duration = (uint16_t)(remaining > IRTX_RMT_MAX_DURATION_US ? IRTX_RMT_MAX_DURATION_US : remaining);
            remaining -= duration;
            if (symbol_index >= symbol_count) {
                ESP_LOGE(TAG, "transmit: symbol buffer overflow");
                free(symbols);
                return ESP_ERR_INVALID_SIZE;
            }
            if (slot == 0) {
                symbols[symbol_index].level0    = level;
                symbols[symbol_index].duration0 = duration;
                slot                            = 1;
            } else {
                symbols[symbol_index].level1    = level;
                symbols[symbol_index].duration1 = duration;
                symbol_index++;
                slot = 0;
            }
        }
    }

    rmt_transmit_config_t transmit_config = {
        .loop_count = 0,
    };
    err = rmt_transmit(s_tx_channel, s_copy_encoder, symbols, symbol_count * sizeof(rmt_symbol_word_t), &transmit_config);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "transmit: failed to start RMT transmission: %s", esp_err_to_name(err));
        free(symbols);
        return err;
    }

    int timeout_ms = (int)(total_duration_us / 1000ULL) + 1000;
    if (timeout_ms > 60000) {
        timeout_ms = 60000;
    }
    err = rmt_tx_wait_all_done(s_tx_channel, timeout_ms);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "transmit: RMT transmission failed: %s", esp_err_to_name(err));
        free(symbols);
        return err;
    }

    free(symbols);
    ESP_LOGI(TAG, "transmitted %u pulses in %u symbols", (unsigned)pulse_count, (unsigned)symbol_count);
    return ESP_OK;
}
