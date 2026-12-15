#ifndef FURUTASYSTEM_TYPES_H
#define FURUTASYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef struct {
  double u;
} furuta_pendulum_deterministic_control_t;

typedef struct {
  double theta;
  double d_theta;
  double phi;
  double d_phi;
} furuta_pendulum_deterministic_angle_reading_t;

typedef struct {
  double theta;
  double d_theta;
  double phi;
  double d_phi;
} furuta_pendulum_deterministic_pendulum_state_t;

typedef union { char none; furuta_pendulum_deterministic_angle_reading_t AngleReading; furuta_pendulum_deterministic_control_t Control; } sysmlc_payload_t;

extern furuta_pendulum_deterministic_pendulum_state_t step(furuta_pendulum_deterministic_pendulum_state_t x, double u, double dt);
extern double restrict_angle(double theta);
extern double swingup_torque(furuta_pendulum_deterministic_angle_reading_t r);
extern double catch_torque(furuta_pendulum_deterministic_angle_reading_t r);
extern double stabilize_torque(furuta_pendulum_deterministic_angle_reading_t r);

#endif /* FURUTASYSTEM_TYPES_H */
