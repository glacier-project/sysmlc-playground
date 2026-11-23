// The Furuta pendulum with a deterministic controller. It is the model in
// ../nondeterministic with two differences:
//   - the controller's guards never overlap, so exactly one transition can accept
//     each reading, whatever order a SysML tool tries them in.
//   - the physics and control laws are C functions, in physics/furuta_physics.c.
package FurutaPendulumDeterministic {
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

    // Physics and control laws
    // Only declared here: the C code with the same names is in physics/furuta_physics.c.
    calc def step             { in x : PendulumState; in u : Real; in dt : Real; return : PendulumState; }
    calc def swingup_torque   { in r : AngleReading; return : Real; }
    calc def catch_torque     { in r : AngleReading; return : Real; }
    calc def stabilize_torque { in r : AngleReading; return : Real; }
    calc def restrict_angle   { in theta : Real; return : Real; }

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
            entry send new AngleReading(FurutaPendulumDeterministic::restrict_angle(x.theta), x.d_theta, x.phi, x.d_phi) via armPort;
        }

        // One physics step.
        transition first running
            accept after 0.005 [s]
            do assign x := FurutaPendulumDeterministic::step(x, latest_u, 0.005)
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

        // Not near the top: keep swinging.
        transition first swingUp
            accept r : AngleReading via armPort
            if abs(r.theta) >= 0.1
            do assign u := FurutaPendulumDeterministic::swingup_torque(r)
            then sendSwingUp;
        transition first sendSwingUp then swingUp;

        // catching: the arm has almost stopped, so the pendulum is balanced.
        // Tell the monitor and start stabilizing.
        transition first catching
            accept r : AngleReading via armPort
            if abs(r.d_phi) < 0.05
            do send new Balanced() via statusPort
            then sendCatchingToStabilizing;
        transition first sendCatchingToStabilizing then stabilizing;

        // The pendulum fell while the arm is still moving: swing up again. (If the
        // arm has stopped, the transition above takes the reading.)
        transition first catching
            accept r : AngleReading via armPort
            if abs(r.theta) > 0.2 and abs(r.d_phi) >= 0.05
            then sendCatchingToSwingUp;
        transition first sendCatchingToSwingUp then swingUp;

        // Arm still moving and pendulum still up: keep catching. The three guards
        // cover every reading, and never two at once.
        transition first catching
            accept r : AngleReading via armPort
            if abs(r.d_phi) >= 0.05 and abs(r.theta) <= 0.2
            do assign u := FurutaPendulumDeterministic::catch_torque(r)
            then sendCatching;
        transition first sendCatching then catching;

        // stabilizing: the pendulum fell, swing up again.
        transition first stabilizing
            accept r : AngleReading via armPort
            if abs(r.theta) > 0.2
            then sendStabilizingToSwingUp;
        transition first sendStabilizingToSwingUp then swingUp;

        // Still up: keep it upright.
        transition first stabilizing
            accept r : AngleReading via armPort
            if abs(r.theta) <= 0.2
            do assign u := FurutaPendulumDeterministic::stabilize_torque(r)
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
