#include <stdbool.h>
#include <stdint.h>

#include "ble/server.h"
#include "esp_err.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "host/ble_hs.h"
#include "host/util/util.h"
#include "irtx/queue.h"
#include "irtx/transmit.h"
#include "irtx/validate.h"
#include "nimble/nimble_port.h"
#include "nimble/nimble_port_freertos.h"
#include "nvs_flash.h"

void ble_store_config_init(void);

static const char* TAG = "remate_main";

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

static void ble_host_task(void* param) {
    (void)param;
    ESP_LOGI(TAG, "NimBLE host task started");
    nimble_port_run();
    nimble_port_freertos_deinit();
}

static void ble_on_sync(void) {
    ESP_LOGI(TAG, "NimBLE host synced");
    esp_err_t err = ble_server_start_advertising();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to start BLE advertising: %s", esp_err_to_name(err));
    }
}

static void ble_on_reset(int reason) {
    ESP_LOGE(TAG, "NimBLE host reset: reason=%d", reason);
}

static esp_err_t init_nvs(void) {
    esp_err_t err = nvs_flash_init();
    if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_LOGE(TAG, "NVS init failed with %s, erasing NVS", esp_err_to_name(err));
        err = nvs_flash_erase();
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to erase NVS: %s", esp_err_to_name(err));
            return err;
        }
        err = nvs_flash_init();
    }
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize NVS: %s", esp_err_to_name(err));
        return err;
    }
    ESP_LOGI(TAG, "NVS initialized");
    return ESP_OK;
}

void app_main(void) {
    esp_err_t err = init_nvs();
    if (err != ESP_OK) {
        return;
    }

    err = irtx_queue_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize IR queue: %s", esp_err_to_name(err));
        return;
    }

    err = irtx_transmit_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize IR transmitter: %s", esp_err_to_name(err));
        irtx_queue_deinit();
        return;
    }

    BaseType_t task_created = xTaskCreate(irtx_task, "irtx_task", 4096, NULL, 5, NULL);
    if (task_created != pdPASS) {
        ESP_LOGE(TAG, "failed to create IR transmit task");
        irtx_transmit_deinit();
        irtx_queue_deinit();
        return;
    }

    err = nimble_port_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize NimBLE: %s", esp_err_to_name(err));
        return;
    }

    ble_hs_cfg.reset_cb        = ble_on_reset;
    ble_hs_cfg.sync_cb         = ble_on_sync;
    ble_hs_cfg.store_status_cb = ble_store_util_status_rr;

    err = ble_server_init();
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to initialize BLE server: %s", esp_err_to_name(err));
        nimble_port_deinit();
        return;
    }

    ble_store_config_init();
    nimble_port_freertos_init(ble_host_task);
    ESP_LOGI(TAG, "Remate firmware started");
}
