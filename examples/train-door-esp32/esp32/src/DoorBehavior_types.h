#ifndef DOORBEHAVIOR_TYPES_H
#define DOORBEHAVIOR_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef union { char none; } sysmlc_payload_t;

extern int32_t setLamp(int32_t mask);

#endif /* DOORBEHAVIOR_TYPES_H */
