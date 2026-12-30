#include "irtx/queue.h"

#include <stdlib.h>
#include <string.h>

#include "esp_log.h"
#include "freertos/queue.h"

#define IRTX_QUEUE_LENGTH          8
#define IRTX_QUEUE_SEND_TIMEOUT_MS 100

static const char* TAG = "irtx_queue";

static QueueHandle_t s_queue = NULL;

esp_err_t irtx_queue_init(void) {
    if (s_queue != NULL) {
        ESP_LOGW(TAG, "queue already initialized");
        return ESP_OK;
    }
    s_queue = xQueueCreate(IRTX_QUEUE_LENGTH, sizeof(irtx_transfer_t));
    if (s_queue == NULL) {
        ESP_LOGE(TAG, "failed to create queue");
        return ESP_ERR_NO_MEM;
    }
    ESP_LOGI(TAG, "queue initialized with %d slots", IRTX_QUEUE_LENGTH);
    return ESP_OK;
}

void irtx_queue_deinit(void) {
    if (s_queue == NULL) {
        return;
    }
    irtx_queue_clear();
    vQueueDelete(s_queue);
    s_queue = NULL;
    ESP_LOGI(TAG, "queue deinitialized");
}

esp_err_t irtx_queue_enqueue(const irtx_transfer_t* transfer) {
    if (s_queue == NULL) {
        ESP_LOGE(TAG, "enqueue: queue not initialized");
        return ESP_ERR_INVALID_STATE;
    }
    esp_err_t err = irtx_validate_transfer(transfer);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "enqueue: rejected invalid transfer: %s", esp_err_to_name(err));
        return err;
    }

    irtx_transfer_t copy = {0};
    memcpy(copy.header, transfer->header, sizeof(copy.header));
    copy.payload_size = transfer->payload_size;
    copy.payload      = (uint8_t*)malloc(copy.payload_size);
    if (copy.payload == NULL) {
        ESP_LOGE(TAG, "enqueue: failed to allocate %u bytes", (unsigned)copy.payload_size);
        return ESP_ERR_NO_MEM;
    }
    memcpy(copy.payload, transfer->payload, copy.payload_size);

    if (xQueueSend(s_queue, &copy, pdMS_TO_TICKS(IRTX_QUEUE_SEND_TIMEOUT_MS)) != pdTRUE) {
        ESP_LOGE(TAG, "enqueue: queue full, dropping transfer");
        free(copy.payload);
        return ESP_ERR_TIMEOUT;
    }

    ESP_LOGI(TAG, "enqueued transfer with %u bytes", (unsigned)copy.payload_size);
    return ESP_OK;
}

esp_err_t irtx_queue_receive(irtx_transfer_t* out_transfer, TickType_t timeout) {
    if (s_queue == NULL) {
        ESP_LOGE(TAG, "receive: queue not initialized");
        return ESP_ERR_INVALID_STATE;
    }
    if (out_transfer == NULL) {
        ESP_LOGE(TAG, "receive: null output transfer");
        return ESP_ERR_INVALID_ARG;
    }
    if (xQueueReceive(s_queue, out_transfer, timeout) != pdTRUE) {
        if (timeout != 0) {
            ESP_LOGE(TAG, "receive: timed out waiting for transfer");
        }
        return ESP_ERR_TIMEOUT;
    }
    return ESP_OK;
}

void irtx_transfer_free(irtx_transfer_t* transfer) {
    if (transfer == NULL) {
        return;
    }
    if (transfer->payload != NULL) {
        free(transfer->payload);
        transfer->payload = NULL;
    }
    transfer->payload_size = 0;
}

void irtx_queue_clear(void) {
    if (s_queue == NULL) {
        return;
    }
    irtx_transfer_t transfer = {0};
    int             cleared  = 0;
    while (xQueueReceive(s_queue, &transfer, 0) == pdTRUE) {
        irtx_transfer_free(&transfer);
        memset(&transfer, 0, sizeof(transfer));
        cleared++;
    }
    if (cleared > 0) {
        ESP_LOGI(TAG, "cleared %d queued transfers", cleared);
    }
}
