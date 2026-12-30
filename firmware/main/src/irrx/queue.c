#include "irrx/queue.h"

#include <string.h>

#include "esp_log.h"
#include "freertos/queue.h"

#define IRRX_QUEUE_LENGTH 8

static const char* TAG = "irrx_queue";

static QueueHandle_t s_queue = NULL;

esp_err_t irrx_queue_init(void) {
    if (s_queue != NULL) {
        ESP_LOGW(TAG, "queue already initialized");
        return ESP_OK;
    }
    s_queue = xQueueCreate(IRRX_QUEUE_LENGTH, sizeof(irrx_block_t));
    if (s_queue == NULL) {
        ESP_LOGE(TAG, "failed to create queue");
        return ESP_ERR_NO_MEM;
    }
    ESP_LOGI(TAG, "queue initialized with %d blocks of %d symbols", IRRX_QUEUE_LENGTH, IRRX_BLOCK_SYMBOLS);
    return ESP_OK;
}

void irrx_queue_deinit(void) {
    if (s_queue == NULL) {
        return;
    }
    irrx_queue_clear();
    vQueueDelete(s_queue);
    s_queue = NULL;
    ESP_LOGI(TAG, "queue deinitialized");
}

bool irrx_queue_send_from_isr(const irrx_block_t* block, BaseType_t* higher_priority_task_woken) {
    if (s_queue == NULL || block == NULL) {
        return false;
    }
    return xQueueSendFromISR(s_queue, block, higher_priority_task_woken) == pdTRUE;
}

esp_err_t irrx_queue_receive(irrx_block_t* out_block, TickType_t timeout) {
    if (s_queue == NULL) {
        ESP_LOGE(TAG, "receive: queue not initialized");
        return ESP_ERR_INVALID_STATE;
    }
    if (out_block == NULL) {
        ESP_LOGE(TAG, "receive: null output block");
        return ESP_ERR_INVALID_ARG;
    }
    if (xQueueReceive(s_queue, out_block, timeout) != pdTRUE) {
        return ESP_ERR_TIMEOUT;
    }
    return ESP_OK;
}

void irrx_queue_clear(void) {
    if (s_queue == NULL) {
        return;
    }
    irrx_block_t block;
    int          cleared = 0;
    while (xQueueReceive(s_queue, &block, 0) == pdTRUE) {
        cleared++;
    }
    if (cleared > 0) {
        ESP_LOGI(TAG, "cleared %d queued blocks", cleared);
    }
}
