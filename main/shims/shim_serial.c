#include "BridgingHeader.h"

#include <stdint.h>
#include <string.h>

#include "driver/usb_serial_jtag.h"
#include "esp_err.h"
#include "esp_event.h"
#include "esp_log.h"
#include "esp_netif.h"
#include "esp_mac.h"
#include "esp_system.h"
#include "esp_now.h"
#include "esp_timer.h"
#include "esp_wifi.h"

bool swift_usb_serial_init(uint32_t rx_buffer_size, uint32_t tx_buffer_size) {
    usb_serial_jtag_driver_config_t cfg = {
        .rx_buffer_size = rx_buffer_size,
        .tx_buffer_size = tx_buffer_size,
    };

    return usb_serial_jtag_driver_install(&cfg) == ESP_OK;
}

int32_t swift_usb_serial_write(const uint8_t *data, uint32_t len, uint32_t timeout_ms) {
    if (data == NULL || len == 0) {
        return 0;
    }

    return usb_serial_jtag_write_bytes(data, len, timeout_ms);
}

void swift_usb_serial_deinit(void) {
    usb_serial_jtag_driver_uninstall();
}