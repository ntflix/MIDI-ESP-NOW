#include "BridgingHeader.h"

#include <string.h>

#include "esp_event.h"
#include "esp_netif.h"
#include "esp_mac.h"
#include "esp_now.h"
#include "esp_wifi.h"
#include "nvs_flash.h"

static QueueHandle_t g_espnow_rx_queue = NULL;

static void espnow_recv_callback(const esp_now_recv_info_t *recv_info,
                                  const uint8_t *data, int len) {  
    if (g_espnow_rx_queue == NULL || recv_info == NULL || data == NULL || len <= 0)
        return;

    espnow_rx_frame_t frame = {0};

    if (len > MAX_ESPNOW_PAYLOAD) len = MAX_ESPNOW_PAYLOAD;

    memcpy(frame.payload, data, (size_t)len);
    frame.payload_len = (uint8_t)len;

    if (recv_info->src_addr)
        memcpy(frame.src_addr, recv_info->src_addr, ESP_NOW_ETH_ALEN);

    xQueueSend(g_espnow_rx_queue, &frame, 0);  // non-blocking, drop if full
}


void swift_register_espnow_callback(void) {
    if (g_espnow_rx_queue == NULL) {
        g_espnow_rx_queue = xQueueCreate(RX_RING_BUFFER_SIZE, sizeof(espnow_rx_frame_t));
        if (g_espnow_rx_queue != NULL) {
            esp_now_register_recv_cb(espnow_recv_callback);
        }
    }
}

SwiftQueueHandle swift_get_espnow_rx_queue(void) {
    return (SwiftQueueHandle)g_espnow_rx_queue;
}

bool swift_radio_stack_init(void) {
    esp_err_t err = nvs_flash_init();
    if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        if (nvs_flash_erase() != ESP_OK) {
            return false;
        }
        err = nvs_flash_init();
    }
    if (err != ESP_OK) {
        return false;
    }

    if (esp_netif_init() != ESP_OK) {
        return false;
    }

    err = esp_event_loop_create_default();
    if (err != ESP_OK && err != ESP_ERR_INVALID_STATE) {
        return false;
    }

    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    if (esp_wifi_init(&cfg) != ESP_OK) {
        return false;
    }

    if (esp_wifi_set_mode(WIFI_MODE_STA) != ESP_OK) {
        return false;
    }

    if (esp_wifi_set_ps(WIFI_PS_NONE) != ESP_OK) {
        return false;
    }

    if (esp_wifi_start() != ESP_OK) {
        return false;
    }

    if (esp_now_init() != ESP_OK) {
        return false;
    }

    if (!swift_espnow_add_broadcast_peer()) {
        return false;
    }

    swift_register_espnow_callback();
    return true;
}

bool swift_espnow_add_peer(const uint8_t *mac) {
    if (!mac) return false;
    
    esp_now_peer_info_t peer = {0};
    memcpy(peer.peer_addr, mac, ESP_NOW_ETH_ALEN);
    
    peer.channel = 0; // current WiFi channel
    peer.ifidx   = WIFI_IF_STA;
    peer.encrypt = false;

    esp_err_t err = esp_now_add_peer(&peer);
    return (err == ESP_OK || err == ESP_ERR_ESPNOW_EXIST);
}

bool swift_espnow_add_broadcast_peer(void) {
    const uint8_t broadcast_mac[ESP_NOW_ETH_ALEN] = {0xFF,0xFF,0xFF,0xFF,0xFF,0xFF};
    return swift_espnow_add_peer(broadcast_mac);
}

bool swift_espnow_del_peer(const uint8_t *mac) {
    if (!mac) return false;
    esp_err_t err = esp_now_del_peer(mac);
    return (err == ESP_OK || err == ESP_ERR_ESPNOW_NOT_FOUND);
}

bool swift_espnow_set_pmk(const uint8_t pmk[ESP_NOW_KEY_LEN]) {
    if (pmk == NULL) return false;
    return esp_now_set_pmk(pmk) == ESP_OK;
}

bool swift_espnow_send(const uint8_t *mac, const uint8_t *data, size_t len) {
    if (mac == NULL || data == NULL || len == 0 || len > ESP_NOW_MAX_DATA_LEN)
        return false;
    return esp_now_send(mac, data, len) == ESP_OK;
}

bool swift_get_wifi_sta_mac(uint8_t mac[6]) {
    if (mac == NULL) {
        return false;
    }
    return esp_read_mac(mac, ESP_MAC_WIFI_STA) == ESP_OK;
}

bool swift_get_base_mac(uint8_t mac[6]) {
    if (mac == NULL) return false;
    return esp_read_mac(mac, ESP_MAC_BASE) == ESP_OK;
}