#ifndef MILLINGWORKCELLSYSTEM_TYPES_H
#define MILLINGWORKCELLSYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef enum { MILLING_WORKCELL_CELL_STATUS_OFFLINE, MILLING_WORKCELL_CELL_STATUS_STANDBY, MILLING_WORKCELL_CELL_STATUS_RUNNING, MILLING_WORKCELL_CELL_STATUS_RECOVERING, MILLING_WORKCELL_CELL_STATUS_FAILED } milling_workcell_cell_status_t;
static const char *const milling_workcell_cell_status_names[] = { "offline", "standby", "running", "recovering", "failed" };

typedef struct {
  int32_t level;
} milling_workcell_vibration_spike_t;

typedef struct {
  int32_t pieces;
  double wear;
} milling_workcell_batch_report_t;

typedef union { char none; milling_workcell_batch_report_t BatchReport; milling_workcell_vibration_spike_t VibrationSpike; } sysmlc_payload_t;

#endif /* MILLINGWORKCELLSYSTEM_TYPES_H */
