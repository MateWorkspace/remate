#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "esp_err.h"

#define IRTX_PROTOCOL_VERSION      1
#define IRTX_COMMAND_TYPE_WAVEFORM 0
#define IRTX_HEADER_SIZE           16
#define IRTX_MAX_PULSES            4096
#define IRTX_MAX_PAYLOAD_SIZE      (IRTX_MAX_PULSES * 4)

typedef struct {
        uint16_t chunk_count;
        uint16_t chunk_size;
        uint32_t total_size;
        uint32_t checksum;
} irtx_header_t;

typedef struct {
        uint8_t  header[IRTX_HEADER_SIZE];
        uint8_t* payload;
        size_t   payload_size;
} irtx_transfer_t;

uint32_t irtx_crc32(const uint8_t* data, size_t len);

esp_err_t irtx_parse_header(const uint8_t* header, size_t header_len, uint16_t max_write_payload, irtx_header_t* out_header);

esp_err_t irtx_validate_transfer(const irtx_transfer_t* transfer);
