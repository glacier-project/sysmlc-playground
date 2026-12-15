#ifndef CHARGINGSTATIONSYSTEM_TYPES_H
#define CHARGINGSTATIONSYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef struct {
  int32_t code;
} charging_station_auth_result_t;

typedef struct {
  double energy;
  int32_t sessions;
} charging_station_session_report_t;

typedef union { char none; charging_station_auth_result_t AuthResult; charging_station_session_report_t SessionReport; } sysmlc_payload_t;

#endif /* CHARGINGSTATIONSYSTEM_TYPES_H */
