#ifndef BATCHREACTORSYSTEM_TYPES_H
#define BATCHREACTORSYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef struct {
  double bar;
} batch_reactor_pressure_reading_t;

typedef struct {
  int32_t count;
} batch_reactor_batch_done_t;

typedef union { char none; batch_reactor_batch_done_t BatchDone; batch_reactor_pressure_reading_t PressureReading; } sysmlc_payload_t;

#endif /* BATCHREACTORSYSTEM_TYPES_H */
