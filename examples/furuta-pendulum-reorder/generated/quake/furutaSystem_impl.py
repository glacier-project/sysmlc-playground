# Auto-generated from SysML TextualRepresentation bodies.
# Do not edit - regenerate from the SysML source instead.

import math

# Inertia / coupling coefficients (Liu et al. 2002 notation)
ALPHA = 0.00260569
BETA = 0.05165675
GAMMA = 9.7055e-4
EPSILON = 0.08103060

# Gravitational acceleration [m/s^2]
G = 9.81

# Natural frequency used in energy calculation
W0 = 6.3

# Swing-up energy multiplier
K = 0.5

# Swing-up control magnitude bound
N = 0.5

# Catch-mode linear-feedback gains
CI1 = -1.04945717118225
CI2 = -0.20432286791216
CI3 = -0.00735846749875
CI4 = -0.00735846749875

# Arm angle set-point used by Catch mode [rad]
PHI2 = -7.0124562

# Stabilize-mode linear-feedback gains
SI1 = -1.70871686211144
SI2 = -0.30395427746831
SI3 = -0.03254225945714
SI4 = -0.05808270221773

# Arm angle set-point used by Stabilize mode [rad]
PHI0 = 0.0

def _sign(x):
    return float((x > 0.0) - (x < 0.0))

def _energy(theta, d_theta):
    return 0.5 * d_theta * d_theta / (W0 * W0) + math.cos(theta) - 1.0


def step(x, u, dt):
    x0 = x.theta
    x1 = x.d_theta
    x3 = x.d_phi

    sin0 = math.sin(x0)
    cos0 = math.cos(x0)

    # Common denominator
    denom = ALPHA * BETA + (ALPHA * sin0) ** 2 - (GAMMA * cos0) ** 2

    ab_asq = ALPHA * BETA + (ALPHA * sin0) ** 2

    x0_dot = x1

    x1_dot = (1.0 / denom) * (
        ab_asq * (x3 ** 2) * sin0 * cos0
        - (GAMMA * x1) ** 2 * sin0 * cos0
        + 2.0 * ALPHA * GAMMA * x1 * x3 * sin0 * (cos0 ** 2)
        - GAMMA * cos0 * G * u
        + ab_asq * EPSILON / ALPHA * sin0
    )

    x2_dot = x3

    # NOTE: the original LF source used cos(d_theta) here, a transcription
    # error. Corrected to cos(theta) = cos0, matching the standard Furuta
    # derivation and the Ptolemy II reference model.
    x3_dot = (1.0 / denom) * (
        -GAMMA * ALPHA * (x3 ** 2) * sin0 * (cos0 ** 2)
        - GAMMA * EPSILON * sin0 * cos0
        + GAMMA * ALPHA * (x1 ** 2) * sin0
        - 2.0 * (ALPHA ** 2) * x1 * x3 * sin0 * cos0
        + ALPHA * G * u
    )

    return type(x)(
        theta=x.theta + x0_dot * dt,
        d_theta=x.d_theta + x1_dot * dt,
        phi=x.phi + x2_dot * dt,
        d_phi=x.d_phi + x3_dot * dt,
    )


def swingup_torque(r):
    th = restrict_angle(r.theta)
    e = _energy(th, r.d_theta)
    c = _sign(r.d_theta * math.cos(th))
    return _sign(e) * min(math.fabs(K * e), N) * c


def catch_torque(r):
    th = restrict_angle(r.theta)
    return -1.0 * (
        th * CI1 + r.d_theta * CI2 + (r.phi - PHI2) * CI3 + r.d_phi * CI4
    )


def stabilize_torque(r):
    th = restrict_angle(r.theta)
    return -1.0 * (
        th * SI1 + r.d_theta * SI2 + (r.phi - PHI0) * SI3 + r.d_phi * SI4
    )


def restrict_angle(theta):
    pi = math.pi
    return (math.fmod(math.fabs(theta) + pi, 2 * pi) - pi) * _sign(theta)
