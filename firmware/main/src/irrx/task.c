#include "irrx/task.h"

#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>

#include "ble/rx_notify.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "irrx/handler.h"
#include "irrx/queue.h"
#include "irtx/validate.h"

#define IRRX_TASK_STACK_SIZE 4096
#define IRRX_TASK_PRIORITY   4
#define IRRX_QUEUE_WAIT_MS   100

static const char* TAG = "irrx_task";

typedef struct {
        uint32_t* pulses;
        size_t    count;
        bool      last_is_mark;
        bool      started;
        bool      overflow;
} decode_frame_t;

static void decode_frame_reset(decode_frame_t* frame) {
    frame->count        = 0;
    frame->last_is_mark = false;
    frame->started      = false;
    frame->overflow     = false;
}

static void decode_segment(decode_frame_t* frame, bool is_mark, uint32_t duration_us) {
    if (frame->overflow || duration_us == 0) {
        return;
    }
    if (!frame->started) {
        if (!is_mark) {
            return;
        }
        frame->started = true;
    }

    if (frame->count > 0 && is_mark == frame->last_is_mark) {
        uint32_t last = frame->pulses[frame->count - 1];
        if (last > UINT32_MAX - duration_us) {
            frame->overflow = true;
            return;
        }
        frame->pulses[frame->count - 1] = last + duration_us;
        return;
    }

    if (frame->count >= IRTX_MAX_PULSES) {
        frame->overflow = true;
        return;
    }
    frame->pulses[frame->count++] = duration_us;
    frame->last_is_mark           = is_mark;
}

static void decode_block(decode_frame_t* frame, const irrx_block_t* block) {
    for (uint16_t i = 0; i < block->count && !frame->overflow; i++) {
        const rmt_symbol_word_t* symbol = &block->symbols[i];
        decode_segment(frame, symbol->level0 != 0U, (uint32_t)symbol->duration0 * IRRX_TICK_US);
        decode_segment(frame, symbol->level1 != 0U, (uint32_t)symbol->duration1 * IRRX_TICK_US);
    }
}

static void irrx_task(void* arg) {
    (void)arg;

    decode_frame_t frame = {
        .pulses = (uint32_t*)malloc(IRTX_MAX_PULSES * sizeof(uint32_t)),
    };
    if (frame.pulses == NULL) {
        ESP_LOGE(TAG, "failed to allocate %u-byte pulse buffer", (unsigned)(IRTX_MAX_PULSES * sizeof(uint32_t)));
        vTaskDelete(NULL);
        return;
    }
    decode_frame_reset(&frame);
    bool indicated = false;
    ESP_LOGI(TAG, "IR receive task started");

    for (;;) {
        irrx_block_t block = {0};
        esp_err_t    err   = irrx_queue_receive(&block, pdMS_TO_TICKS(IRRX_QUEUE_WAIT_MS));
        if (err == ESP_ERR_TIMEOUT) {
            irrx_handler_recover();
            continue;
        }
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to receive queued block: %s", esp_err_to_name(err));
            irrx_handler_recover();
            continue;
        }

        if (block.overflow) {
            ESP_LOGE(TAG, "dropping captured frame: RMT RX queue overflow");
            decode_frame_reset(&frame);
            indicated = false;
            irrx_handler_recover();
            continue;
        }

        if (!indicated && block.count > 0) {
            indicated = true;
            irrx_handler_indicate_frame();
        }
        if (!frame.overflow && block.count > 0) {
            decode_block(&frame, &block);
        }
        irrx_handler_recover();

        if (!block.is_last) {
            continue;
        }

        if (frame.overflow) {
            ESP_LOGE(TAG, "dropping received waveform: exceeds %d pulses", IRTX_MAX_PULSES);
        } else {
            // The terminal space is the idle line until the capture timeout,
            // not a measured protocol segment; omit it from the waveform.
            if (frame.count > 0 && (frame.count % 2U) == 0U) {
                frame.count--;
            }
            if (frame.count == 0) {
                ESP_LOGE(TAG, "dropping received waveform: no pulses captured");
            } else if (!ble_rx_notify_is_ready()) {
                ESP_LOGI(TAG, "captured %u pulses; BLE RX notify not ready", (unsigned)frame.count);
            } else {
                err = ble_rx_notify_send(frame.pulses, frame.count);
                if (err != ESP_OK) {
                    ESP_LOGE(TAG, "failed to notify received waveform: %s", esp_err_to_name(err));
                } else {
                    ESP_LOGI(TAG, "notified received waveform: %u pulses (%u bytes)", (unsigned)frame.count, (unsigned)(frame.count * sizeof(uint32_t)));
                }
            }
        }

        decode_frame_reset(&frame);
        indicated = false;
    }
}

esp_err_t irrx_task_start(void) {
    BaseType_t task_created = xTaskCreate(irrx_task, "irrx_task", IRRX_TASK_STACK_SIZE, NULL, IRRX_TASK_PRIORITY, NULL);
    if (task_created != pdPASS) {
        return ESP_ERR_NO_MEM;
    }
    return ESP_OK;
}
