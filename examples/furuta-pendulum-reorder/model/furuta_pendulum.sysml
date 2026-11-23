// The Furuta pendulum from ../furuta-pendulum/model/nondeterministic, with one change:
// in `catching`, the "keep catching" transition is now declared first.
//
// Rosetta fires the first transition, in declaration order, that accepts a reading.
// "Keep catching" has no guard, so it now accepts every reading: the two transitions
// below it never fire, the pendulum never reaches `stabilizing`, and the test fails.
// SysML allows both orders. Only the order changed.
package FurutaPendulumReorder {
    private import ScalarValues::*;
    private import NumericalFunctions::*;
    private import SI::*;

    // Data

    // The pendulum's state: theta is the pendulum angle (0 = upright), phi the arm
    // angle. It starts hanging down at theta = -pi, as in Lee's model. The sign
    // matters: the controller's constants are tuned for a swing-up from -pi.
    attribute def PendulumState {
        attribute theta   : Real default -3.14159;
        attribute d_theta : Real default 0.0;
        attribute phi     : Real default 0.0;
        attribute d_phi   : Real default 0.0;
    }

    // What the controller reads from the pendulum.
    item def AngleReading {
        attribute theta   : Real;
        attribute d_theta : Real;
        attribute phi     : Real;
        attribute d_phi   : Real;
    }

    // The torque the controller applies to the arm.
    item def Control { attribute u : Real; }

    // Sent to the monitor when the pendulum is balanced.
    item def Balanced;

    // Physics and control laws, written in Python
    // The constants and helpers shared by all functions come first. Each calc def
    // then holds just its own function.

    rep scaffolding language "Python"
        /*
         * import math
         *
         * # Inertia / coupling coefficients (Liu et al. 2002 notation)
         * ALPHA = 0.00260569
         * BETA = 0.05165675
         * GAMMA = 9.7055e-4
         * EPSILON = 0.08103060
         *
         * # Gravitational acceleration [m/s^2]
         * G = 9.81
         *
         * # Natural frequency used in energy calculation
         * W0 = 6.3
         *
         * # Swing-up energy multiplier
         * K = 0.5
         *
         * # Swing-up control magnitude bound
         * N = 0.5
         *
         * # Catch-mode linear-feedback gains
         * CI1 = -1.04945717118225
         * CI2 = -0.20432286791216
         * CI3 = -0.00735846749875
         * CI4 = -0.00735846749875
         *
         * # Arm angle set-point used by Catch mode [rad]
         * PHI2 = -7.0124562
         *
         * # Stabilize-mode linear-feedback gains
         * SI1 = -1.70871686211144
         * SI2 = -0.30395427746831
         * SI3 = -0.03254225945714
         * SI4 = -0.05808270221773
         *
         * # Arm angle set-point used by Stabilize mode [rad]
         * PHI0 = 0.0
         *
         * def _sign(x):
         *     return float((x > 0.0) - (x < 0.0))
         *
         * def _energy(theta, d_theta):
         *     return 0.5 * d_theta * d_theta / (W0 * W0) + math.cos(theta) - 1.0
         */

    calc def step {
        in x : PendulumState;
        in u : Real;
        in dt : Real;
        return : PendulumState;

        rep impl language "Python"
            /*
             * def step(x, u, dt):
             *     x0 = x.theta
             *     x1 = x.d_theta
             *     x3 = x.d_phi
             *
             *     sin0 = math.sin(x0)
             *     cos0 = math.cos(x0)
             *
             *     # Common denominator
             *     denom = ALPHA * BETA + (ALPHA * sin0) ** 2 - (GAMMA * cos0) ** 2
             *
             *     ab_asq = ALPHA * BETA + (ALPHA * sin0) ** 2
             *
             *     x0_dot = x1
             *
             *     x1_dot = (1.0 / denom) * (
             *         ab_asq * (x3 ** 2) * sin0 * cos0
             *         - (GAMMA * x1) ** 2 * sin0 * cos0
             *         + 2.0 * ALPHA * GAMMA * x1 * x3 * sin0 * (cos0 ** 2)
             *         - GAMMA * cos0 * G * u
             *         + ab_asq * EPSILON / ALPHA * sin0
             *     )
             *
             *     x2_dot = x3
             *
             *     # NOTE: the original LF source used cos(d_theta) here, a transcription
             *     # error. Corrected to cos(theta) = cos0, matching the standard Furuta
             *     # derivation and the Ptolemy II reference model.
             *     x3_dot = (1.0 / denom) * (
             *         -GAMMA * ALPHA * (x3 ** 2) * sin0 * (cos0 ** 2)
             *         - GAMMA * EPSILON * sin0 * cos0
             *         + GAMMA * ALPHA * (x1 ** 2) * sin0
             *         - 2.0 * (ALPHA ** 2) * x1 * x3 * sin0 * cos0
             *         + ALPHA * G * u
             *     )
             *
             *     return type(x)(
             *         theta=x.theta + x0_dot * dt,
             *         d_theta=x.d_theta + x1_dot * dt,
             *         phi=x.phi + x2_dot * dt,
             *         d_phi=x.d_phi + x3_dot * dt,
             *     )
             */
    }
    calc def swingup_torque {
        in r : AngleReading;
        return : Real;

        rep impl language "Python"
            /*
             * def swingup_torque(r):
             *     th = restrict_angle(r.theta)
             *     e = _energy(th, r.d_theta)
             *     c = _sign(r.d_theta * math.cos(th))
             *     return _sign(e) * min(math.fabs(K * e), N) * c
             */
    }

    calc def catch_torque {
        in r : AngleReading;
        return : Real;

        rep impl language "Python"
            /*
             * def catch_torque(r):
             *     th = restrict_angle(r.theta)
             *     return -1.0 * (
             *         th * CI1 + r.d_theta * CI2 + (r.phi - PHI2) * CI3 + r.d_phi * CI4
             *     )
             */
    }

    calc def stabilize_torque {
        in r : AngleReading;
        return : Real;

        rep impl language "Python"
            /*
             * def stabilize_torque(r):
             *     th = restrict_angle(r.theta)
             *     return -1.0 * (
             *         th * SI1 + r.d_theta * SI2 + (r.phi - PHI0) * SI3 + r.d_phi * SI4
             *     )
             */
    }

    calc def restrict_angle {
        in theta : Real;
        return : Real;

        rep impl language "Python"
            /*
             * def restrict_angle(theta):
             *     pi = math.pi
             *     return (math.fmod(math.fabs(theta) + pi, 2 * pi) - pi) * _sign(theta)
             */
    }

    // The pendulum
    // Every 5 ms it moves one physics step and sends the new reading, then waits in
    // `broadcasting` until the controller answers with a torque.
    state def PendulumSimulation {
        attribute x : PendulumState;
        attribute latest_u : Real := 0.0;
        port armPort;

        entry; then running;

        state running;
        state broadcasting {
            // theta is wrapped into (-pi, pi], so the controller's "near the top"
            // test works after any number of turns.
            entry send new AngleReading(FurutaPendulumReorder::restrict_angle(x.theta), x.d_theta, x.phi, x.d_phi) via armPort;
        }

        // One physics step.
        transition first running
            accept after 0.005 [s]
            do assign x := FurutaPendulumReorder::step(x, latest_u, 0.005)
            then broadcasting;

        // The controller's answer: keep the torque for the next step. This is the
        // only way out of `broadcasting`, so the pendulum and the controller move in
        // lockstep: reading, torque, reading, torque.
        transition first broadcasting
            accept c : Control via armPort
            do assign latest_u := c.u
            then running;
    }

    // The controller
    // Three modes: swingUp pumps energy in until the pendulum is near the top,
    // catching slows the arm down, stabilizing holds the pendulum upright.
    //
    // The thresholds are Lee's:
    //   |theta| < 0.1   near the top, from swingUp to catching
    //   |d_phi| < 0.05  arm almost still, from catching to stabilizing
    //   |theta| > 0.2   fallen, back to swingUp
    state def PendulumController {
        attribute u : Real := 0.0;
        port armPort;
        port statusPort;

        entry; then swingUp;

        // The three modes.
        state swingUp;
        state catching;
        state stabilizing;

        // The controller must answer every reading with a torque, or the pendulum
        // waits forever. A transition computes the torque in its `do`, and the next
        // state sends it on entry, since a transition has room for one action only.
        // There is one such state per transition: sendSwingUp stays in swingUp,
        // sendSwingUpToCatching moves to catching, and so on.
        state sendSwingUp {
            entry send new Control(u) via armPort;
        }
        state sendSwingUpToCatching {
            entry send new Control(u) via armPort;
        }

        state sendCatching {
            entry send new Control(u) via armPort;
        }
        state sendCatchingToStabilizing {
            entry send new Control(u) via armPort;
        }
        state sendCatchingToSwingUp {
            entry send new Control(u) via armPort;
        }

        state sendStabilizing {
            entry send new Control(u) via armPort;
        }
        state sendStabilizingToSwingUp {
            entry send new Control(u) via armPort;
        }

        // swingUp: near the top, start catching.
        transition first swingUp
            accept r : AngleReading via armPort
            if abs(r.theta) < 0.1
            then sendSwingUpToCatching;
        transition first sendSwingUpToCatching then catching;

        // Otherwise keep swinging.
        transition first swingUp
            accept r : AngleReading via armPort
            do assign u := FurutaPendulumReorder::swingup_torque(r)
            then sendSwingUp;
        transition first sendSwingUp then swingUp;

        // catching: keep catching. This transition used to come last. Declared first,
        // it takes every reading, so the two below never fire.
        transition first catching
            accept r : AngleReading via armPort
            do assign u := FurutaPendulumReorder::catch_torque(r)
            then sendCatching;

        // The arm has almost stopped, so the pendulum is balanced.
        // Tell the monitor and start stabilizing.
        transition first catching
            accept r : AngleReading via armPort
            if abs(r.d_phi) < 0.05
            do send new Balanced() via statusPort
            then sendCatchingToStabilizing;
        transition first sendCatchingToStabilizing then stabilizing;

        // The pendulum fell: swing up again.
        transition first catching
            accept r : AngleReading via armPort
            if abs(r.theta) > 0.2
            then sendCatchingToSwingUp;
        transition first sendCatchingToSwingUp then swingUp;
        transition first sendCatching then catching;

        // stabilizing: the pendulum fell, swing up again.
        transition first stabilizing
            accept r : AngleReading via armPort
            if abs(r.theta) > 0.2
            then sendStabilizingToSwingUp;
        transition first sendStabilizingToSwingUp then swingUp;

        // Otherwise keep it upright.
        transition first stabilizing
            accept r : AngleReading via armPort
            do assign u := FurutaPendulumReorder::stabilize_torque(r)
            then sendStabilizing;
        transition first sendStabilizing then stabilizing;
    }

    // The test
    // Passes when the controller reports Balanced. Fails if that takes more than
    // 15 s. Lee's model balances in about 3 s.
    state def FurutaMonitor {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port statusPort;

        entry; then waiting;
        state waiting;
        state fail {
            entry assign verdict := 1;
        }

        transition first waiting accept Balanced via statusPort then done;
        transition first waiting accept after 15 [s] then fail;
        transition first fail then done;
    }

    // Parts and wiring
    part def PendulumSim {
        port armPort;
        exhibit state : PendulumSimulation;
    }

    part def Controller {
        port armPort;
        port statusPort;
        exhibit state : PendulumController;
    }

    part def Monitor {
        port statusPort;
        exhibit state : FurutaMonitor;
    }

    part furutaSystem {
        part sim  : PendulumSim;
        part ctrl : Controller;
        part mon  : Monitor;
        // Readings go to the controller, torques come back.
        interface sim.armPort  to ctrl.armPort;
        interface ctrl.statusPort to mon.statusPort;
    }
}
