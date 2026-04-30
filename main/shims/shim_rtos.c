#include "BridgingHeader.h"

#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"
#include "freertos/task.h"
#include "esp_timer.h"

SwiftQueueHandle swift_queue_create(uint32_t queue_length, uint32_t item_size) {
    return (SwiftQueueHandle)xQueueCreate(queue_length, item_size);
}

int32_t swift_queue_send(SwiftQueueHandle queue, const void *item, uint32_t ticks_to_wait) {
    return (int32_t)xQueueSend((QueueHandle_t)queue, item, (TickType_t)ticks_to_wait);
}

int32_t swift_queue_receive(SwiftQueueHandle queue, void *buffer, uint32_t ticks_to_wait) {
    return (int32_t)xQueueReceive((QueueHandle_t)queue, buffer, ticks_to_wait);
}

void swift_queue_delete(SwiftQueueHandle queue) {
    vQueueDelete((QueueHandle_t)queue);
}

void swift_task_delay(uint32_t ticks_to_delay) {
    vTaskDelay(ticks_to_delay);
}

uint32_t swift_get_time_ms(void) {
    return (uint32_t)(esp_timer_get_time() / 1000);
}
