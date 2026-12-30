#include "irtx/task.h"

#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "irtx/queue.h"
#include "irtx/transmit.h"
#include "irtx/validate.h"

#define IRTX_TASK_STACK_SIZE 4096
#define IRTX_TASK_PRIORITY   5

static const char* TAG = "irtx_task";

static void irtx_task(void* arg) {
    (void)arg;
    ESP_LOGI(TAG, "IR transmit task started");
    for (;;) {
        irtx_transfer_t transfer = {0};
        esp_err_t       err      = irtx_queue_receive(&transfer, portMAX_DELAY);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to receive queued transfer: %s", esp_err_to_name(err));
            continue;
        }

        err = irtx_validate_transfer(&transfer);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "dequeued transfer failed validation: %s", esp_err_to_name(err));
            irtx_queue_clear();
            irtx_transfer_free(&transfer);
            continue;
        }

        err = irtx_transmit(&transfer);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "IR transmission failed: %s; clearing queued transfers", esp_err_to_name(err));
            irtx_queue_clear();
        } else {
            ESP_LOGI(TAG, "IR transmission completed");
        }
        irtx_transfer_free(&transfer);
    }
}

esp_err_t irtx_task_start(void) {
    BaseType_t task_created = xTaskCreate(irtx_task, "irtx_task", IRTX_TASK_STACK_SIZE, NULL, IRTX_TASK_PRIORITY, NULL);
    if (task_created != pdPASS) {
        return ESP_ERR_NO_MEM;
    }
    return ESP_OK;
}
