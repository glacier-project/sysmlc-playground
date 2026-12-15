#ifndef LEVELCROSSINGSYSTEM_TYPES_H
#define LEVELCROSSINGSYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef struct {
  int32_t severity;
} level_crossing_barrier_fault_t;

typedef union { char none; level_crossing_barrier_fault_t BarrierFault; } sysmlc_payload_t;

#endif /* LEVELCROSSINGSYSTEM_TYPES_H */
