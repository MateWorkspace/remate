#include "irtx/validate.h"

#include <string.h>

#include "esp_log.h"

static const char* TAG = "irtx_validate";

static uint16_t read_u16_le(const uint8_t* data) {
    return (uint16_t)data[0] | ((uint16_t)data[1] << 8);
}

static uint32_t read_u32_le(const uint8_t* data) {
    return (uint32_t)data[0] | ((uint32_t)data[1] << 8) | ((uint32_t)data[2] << 16) | ((uint32_t)data[3] << 24);
}

uint32_t irtx_crc32(const uint8_t* data, size_t len) {
    uint32_t crc = 0xFFFFFFFFU;
    for (size_t i = 0; i < len; i++) {
        crc ^= (uint32_t)data[i];
        for (int bit = 0; bit < 8; bit++) {
            if ((crc & 1U) != 0U) {
                crc = (crc >> 1) ^ 0xEDB88320U;
            } else {
                crc >>= 1;
            }
        }
    }
    return crc ^ 0xFFFFFFFFU;
}

esp_err_t irtx_parse_header(const uint8_t* header, size_t header_len, uint16_t max_write_payload, irtx_header_t* out_header) {
    if (header == NULL || out_header == NULL) {
        ESP_LOGE(TAG, "parse_header: null argument");
        return ESP_ERR_INVALID_ARG;
    }
    if (header_len != IRTX_HEADER_SIZE) {
        ESP_LOGE(TAG, "parse_header: expected %d bytes, got %u", IRTX_HEADER_SIZE, (unsigned)header_len);
        return ESP_ERR_INVALID_SIZE;
    }
    if (header[0] != 0x52 || header[1] != 0x4D) {
        ESP_LOGE(TAG, "parse_header: invalid magic %02x %02x", header[0], header[1]);
        return ESP_ERR_INVALID_ARG;
    }
    if (header[2] != IRTX_PROTOCOL_VERSION) {
        ESP_LOGE(TAG, "parse_header: unsupported protocol version %u", header[2]);
        return ESP_ERR_NOT_SUPPORTED;
    }
    if (header[3] != IRTX_COMMAND_TYPE_WAVEFORM) {
        ESP_LOGE(TAG, "parse_header: unsupported command type %u", header[3]);
        return ESP_ERR_NOT_SUPPORTED;
    }

    irtx_header_t parsed = {
        .chunk_count = read_u16_le(&header[4]),
        .chunk_size  = read_u16_le(&header[6]),
        .total_size  = read_u32_le(&header[8]),
        .checksum    = read_u32_le(&header[12]),
    };

    if (parsed.chunk_count == 0) {
        ESP_LOGE(TAG, "parse_header: chunk_count is zero");
        return ESP_ERR_INVALID_ARG;
    }
    if (parsed.chunk_size == 0) {
        ESP_LOGE(TAG, "parse_header: chunk_size is zero");
        return ESP_ERR_INVALID_ARG;
    }
    if (max_write_payload < IRTX_HEADER_SIZE) {
        ESP_LOGE(TAG, "parse_header: ATT payload %u cannot fit header", max_write_payload);
        return ESP_ERR_INVALID_SIZE;
    }
    if (parsed.chunk_size > max_write_payload) {
        ESP_LOGE(TAG, "parse_header: chunk_size %u exceeds ATT payload %u", parsed.chunk_size, max_write_payload);
        return ESP_ERR_INVALID_SIZE;
    }
    if (parsed.total_size < 4 || parsed.total_size > IRTX_MAX_PAYLOAD_SIZE) {
        ESP_LOGE(TAG, "parse_header: total_size %u outside 4..%d", parsed.total_size, IRTX_MAX_PAYLOAD_SIZE);
        return ESP_ERR_INVALID_SIZE;
    }
    if ((parsed.total_size % 4U) != 0U) {
        ESP_LOGE(TAG, "parse_header: total_size %u is not a multiple of 4", parsed.total_size);
        return ESP_ERR_INVALID_SIZE;
    }
    uint32_t expected_chunks = (parsed.total_size + parsed.chunk_size - 1U) / parsed.chunk_size;
    if (expected_chunks != parsed.chunk_count) {
        ESP_LOGE(TAG, "parse_header: chunk_count %u does not match expected %u", parsed.chunk_count, expected_chunks);
        return ESP_ERR_INVALID_ARG;
    }

    *out_header = parsed;
    return ESP_OK;
}

esp_err_t irtx_validate_transfer(const irtx_transfer_t* transfer) {
    if (transfer == NULL) {
        ESP_LOGE(TAG, "validate_transfer: null transfer");
        return ESP_ERR_INVALID_ARG;
    }
    if (transfer->payload == NULL) {
        ESP_LOGE(TAG, "validate_transfer: null payload");
        return ESP_ERR_INVALID_ARG;
    }

    irtx_header_t header;
    esp_err_t     err = irtx_parse_header(transfer->header, sizeof(transfer->header), UINT16_MAX, &header);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "validate_transfer: header validation failed: %s", esp_err_to_name(err));
        return err;
    }
    if (transfer->payload_size != header.total_size) {
        ESP_LOGE(TAG, "validate_transfer: payload size %u does not match header %u", (unsigned)transfer->payload_size, header.total_size);
        return ESP_ERR_INVALID_SIZE;
    }

    uint32_t crc = irtx_crc32(transfer->payload, transfer->payload_size);
    if (crc != header.checksum) {
        ESP_LOGE(TAG, "validate_transfer: checksum mismatch, expected 0x%08x got 0x%08x", header.checksum, crc);
        return ESP_ERR_INVALID_CRC;
    }

    for (size_t offset = 0; offset < transfer->payload_size; offset += 4) {
        uint32_t duration = read_u32_le(&transfer->payload[offset]);
        if (duration == 0) {
            ESP_LOGE(TAG, "validate_transfer: pulse %u has zero duration", (unsigned)(offset / 4));
            return ESP_ERR_INVALID_ARG;
        }
    }

    return ESP_OK;
}
