/* ESP32-C6 build. The board's RGB LED on GPIO 8 shows the door state, and the
 * serial log prints it with the time since boot, like the host build.
 * The LED code follows Led.ulf in lf-esp-idf-uc-template. */
#include <stdio.h>
#include "esp_timer.h"
#include "led_strip.h"
#include "lamp.h"

static led_strip_handle_t led;

int32_t setLamp(int32_t mask)
{
    if (!led) {    /* set up the LED on the first call */
        led_strip_config_t strip = { .strip_gpio_num = 8, .max_leds = 1 };
        led_strip_rmt_config_t rmt = { 0 };
        led_strip_new_rmt_device(&strip, &rmt, &led);
    }
    if (mask == LAMP_GREEN)    led_strip_set_pixel(led, 0, 0, 40, 0);
    else if (mask == LAMP_RED) led_strip_set_pixel(led, 0, 40, 0, 0);
    else                       led_strip_set_pixel(led, 0, 0, 0, 0);
    led_strip_refresh(led);
    printf("[%5.2f s] LAMP %s\n", esp_timer_get_time() / 1e6,
           mask == LAMP_GREEN ? "green (opened)" : mask == LAMP_RED ? "red (blocked)" : "off (closed)");
    return mask;
}
