#include "irrx/handler.h"

#include <string.h>

#include "driver/gpio.h"
#include "driver/rmt_rx.h"
#include "esp_log.h"
#include "esp_timer.h"
#include "irrx/queue.h"

#define IRRX_IDLE_TIMEOUT_NS (IRRX_IDLE_TIMEOUT_US * 1000U)

static const char* TAG = "irrx_handler";

static rmt_channel_handle_t s_rx_channel = NULL;
static esp_timer_handle_t   s_led_timer  = NULL;
static rmt_symbol_word_t    s_rx_buffer[IRRX_BLOCK_SYMBOLS];
static irrx_block_t         s_isr_block;
static volatile esp_err_t   s_rearm_error = ESP_OK;
static bool                 s_dropping    = false;

static rmt_receive_config_t s_receive_config = {
    .signal_range_min_ns = IRRX_GLITCH_FILTER_NS,
    .signal_range_max_ns = IRRX_IDLE_TIMEOUT_NS,
    .flags               = {.en_partial_rx = 1},
};

static void irrx_led_timer_callback(void* arg) {
    (void)arg;
    esp_err_t err = gpio_set_level(RECEIVE_LED_PIN, !IRRX_LED_ACTIVE_LEVEL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to turn off receive LED: %s", esp_err_to_name(err));
    }
}

void irrx_handler_indicate_frame(void) {
    if (s_led_timer == NULL) {
        return;
    }
    esp_err_t err = gpio_set_level(RECEIVE_LED_PIN, IRRX_LED_ACTIVE_LEVEL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to turn on receive LED: %s", esp_err_to_name(err));
        return;
    }
    err = esp_timer_stop(s_led_timer);
    if (err != ESP_OK && err != ESP_ERR_INVALID_STATE) {
        ESP_LOGE(TAG, "failed to stop receive LED timer: %s", esp_err_to_name(err));
    }
    err = esp_timer_start_once(s_led_timer, (uint64_t)IRRX_LED_PULSE_MS * 1000ULL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to start receive LED timer: %s", esp_err_to_name(err));
    }
}

static bool irrx_rx_done_callback(rmt_channel_handle_t rx_chan, const rmt_rx_done_event_data_t* edata, void* user_ctx) {
    (void)rx_chan;
    (void)user_ctx;

    BaseType_t woken   = pdFALSE;
    bool       is_last = edata->flags.is_last;
    size_t     count   = edata->num_symbols;
    if (count > IRRX_BLOCK_SYMBOLS) {
        count = IRRX_BLOCK_SYMBOLS;
    }

    if (!s_dropping) {
        memset(&s_isr_block, 0, sizeof(s_isr_block));
        s_isr_block.count    = (uint16_t)count;
        s_isr_block.is_last  = is_last;
        s_isr_block.overflow = false;
        if (count > 0) {
            memcpy(s_isr_block.symbols, edata->received_symbols, count * sizeof(rmt_symbol_word_t));
        }
        if (!irrx_queue_send_from_isr(&s_isr_block, &woken)) {
            s_dropping = true;
        }
    }

    if (is_last) {
        if (s_dropping) {
            memset(&s_isr_block, 0, sizeof(s_isr_block));
            s_isr_block.is_last  = true;
            s_isr_block.overflow = true;
            if (irrx_queue_send_from_isr(&s_isr_block, &woken)) {
                s_dropping = false;
            }
        }
        esp_err_t err = rmt_receive(s_rx_channel, s_rx_buffer, sizeof(s_rx_buffer), &s_receive_config);
        if (err != ESP_OK) {
            s_rearm_error = err;
        }
    }

    return woken == pdTRUE;
}

static esp_err_t irrx_led_init(void) {
    gpio_config_t io_config = {
        .pin_bit_mask = (1ULL << RECEIVE_LED_PIN),
        .mode         = GPIO_MODE_OUTPUT,
        .pull_up_en   = GPIO_PULLUP_DISABLE,
        .pull_down_en = GPIO_PULLDOWN_DISABLE,
        .intr_type    = GPIO_INTR_DISABLE,
    };
    esp_err_t err = gpio_config(&io_config);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to configure receive LED GPIO%d: %s", RECEIVE_LED_PIN, esp_err_to_name(err));
        return err;
    }
    err = gpio_set_level(RECEIVE_LED_PIN, !IRRX_LED_ACTIVE_LEVEL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to turn off receive LED: %s", esp_err_to_name(err));
        return err;
    }

    esp_timer_create_args_t timer_args = {
        .callback        = irrx_led_timer_callback,
        .arg             = NULL,
        .dispatch_method = ESP_TIMER_TASK,
        .name            = "irrx_led",
    };
    err = esp_timer_create(&timer_args, &s_led_timer);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to create receive LED timer: %s", esp_err_to_name(err));
        s_led_timer = NULL;
        return err;
    }
    return ESP_OK;
}

static void irrx_led_deinit(void) {
    if (s_led_timer != NULL) {
        esp_err_t err = esp_timer_stop(s_led_timer);
        if (err != ESP_OK && err != ESP_ERR_INVALID_STATE) {
            ESP_LOGE(TAG, "failed to stop receive LED timer: %s", esp_err_to_name(err));
        }
        err = esp_timer_delete(s_led_timer);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to delete receive LED timer: %s", esp_err_to_name(err));
        }
        s_led_timer = NULL;
    }
    esp_err_t err = gpio_set_level(RECEIVE_LED_PIN, !IRRX_LED_ACTIVE_LEVEL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to turn off receive LED: %s", esp_err_to_name(err));
    }
}

esp_err_t irrx_handler_init(void) {
    if (s_rx_channel != NULL) {
        ESP_LOGW(TAG, "receive handler already initialized");
        return ESP_OK;
    }

    esp_err_t err = irrx_led_init();
    if (err != ESP_OK) {
        return err;
    }

    rmt_rx_channel_config_t rx_config = {
        .gpio_num          = RECEIVE_PIN,
        .clk_src           = RMT_CLK_SRC_DEFAULT,
        .resolution_hz     = IRRX_RESOLUTION_HZ,
        .mem_block_symbols = IRRX_BLOCK_SYMBOLS,
        .intr_priority     = 0,
    };
    rx_config.flags.invert_in = 1;

    err = rmt_new_rx_channel(&rx_config, &s_rx_channel);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to create RMT RX channel: %s", esp_err_to_name(err));
        s_rx_channel = NULL;
        irrx_led_deinit();
        return err;
    }

    rmt_rx_event_callbacks_t callbacks = {
        .on_recv_done = irrx_rx_done_callback,
    };
    err = rmt_rx_register_event_callbacks(s_rx_channel, &callbacks, NULL);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to register RMT RX callbacks: %s", esp_err_to_name(err));
        rmt_del_channel(s_rx_channel);
        s_rx_channel = NULL;
        irrx_led_deinit();
        return err;
    }

    err = rmt_enable(s_rx_channel);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to enable RMT RX channel: %s", esp_err_to_name(err));
        rmt_del_channel(s_rx_channel);
        s_rx_channel = NULL;
        irrx_led_deinit();
        return err;
    }

    s_dropping    = false;
    s_rearm_error = ESP_OK;
    err           = rmt_receive(s_rx_channel, s_rx_buffer, sizeof(s_rx_buffer), &s_receive_config);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "failed to start RMT RX receive: %s", esp_err_to_name(err));
        rmt_disable(s_rx_channel);
        rmt_del_channel(s_rx_channel);
        s_rx_channel = NULL;
        irrx_led_deinit();
        return err;
    }

    ESP_LOGI(TAG, "RMT RX initialized on GPIO%d: resolution=%u Hz, idle timeout=%u ms", RECEIVE_PIN, IRRX_RESOLUTION_HZ, IRRX_IDLE_TIMEOUT_US / 1000U);
    return ESP_OK;
}

void irrx_handler_deinit(void) {
    if (s_rx_channel != NULL) {
        esp_err_t err = rmt_disable(s_rx_channel);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to disable RMT RX channel: %s", esp_err_to_name(err));
        }
        err = rmt_del_channel(s_rx_channel);
        if (err != ESP_OK) {
            ESP_LOGE(TAG, "failed to delete RMT RX channel: %s", esp_err_to_name(err));
        }
        s_rx_channel = NULL;
    }
    irrx_led_deinit();
    s_dropping    = false;
    s_rearm_error = ESP_OK;
}

esp_err_t irrx_handler_recover(void) {
    esp_err_t pending = s_rearm_error;
    if (pending == ESP_OK) {
        return ESP_OK;
    }
    s_rearm_error = ESP_OK;
    if (s_rx_channel == NULL) {
        ESP_LOGE(TAG, "failed to rearm RMT RX: %s", esp_err_to_name(pending));
        return pending;
    }

    ESP_LOGE(TAG, "failed to rearm RMT RX: %s; retrying", esp_err_to_name(pending));
    esp_err_t err = rmt_receive(s_rx_channel, s_rx_buffer, sizeof(s_rx_buffer), &s_receive_config);
    if (err != ESP_OK) {
        s_rearm_error = err;
        ESP_LOGE(TAG, "failed to rearm RMT RX on retry: %s", esp_err_to_name(err));
        return err;
    }
    ESP_LOGI(TAG, "RMT RX rearmed");
    return ESP_OK;
}
