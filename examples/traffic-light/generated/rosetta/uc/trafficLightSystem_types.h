#ifndef TRAFFICLIGHTSYSTEM_TYPES_H
#define TRAFFICLIGHTSYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef enum { TRAFFIC_LIGHT_LIGHT_COLOR_RED, TRAFFIC_LIGHT_LIGHT_COLOR_GREEN, TRAFFIC_LIGHT_LIGHT_COLOR_YELLOW } traffic_light_light_color_t;
static const char *const traffic_light_light_color_names[] = { "red", "green", "yellow" };

typedef union { char none; } sysmlc_payload_t;

#endif /* TRAFFICLIGHTSYSTEM_TYPES_H */
