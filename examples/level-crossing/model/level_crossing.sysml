package LevelCrossing {
    private import ScalarValues::*;
    private import SI::*;
    private import ISQ::DurationValue;

    item def TrainApproaching;
    item def TrainPassed;
    item def Reset;
    item def BarrierFault {
        attribute severity : Integer;
    }
    // Sent when the crossing is open again after a train, so the test can see it.
    item def Reopened;

    // A railway level crossing. When a train approaches, it closes step by step:
    // warning lights, bell, barrier down. It stays closed until the bell has rung
    // out and the train has passed, then opens step by step.
    //
    // A barrier fault sends it to fail-safe, where the barrier stays down until an
    // operator resets it: after a fault, the crossing never reopens by itself.
    state def LevelCrossingBehavior {
        in attribute maxFaults : Integer default 3;
        attribute trainsPassed : Integer := 0;
        attribute faults : Integer := 0;

        port commPort;

        assert constraint counters {
            trainsPassed >= 0 and faults >= 0 and faults <= maxFaults
        }

        entry;
            then open;

        state open;

        // Each step takes a fixed time. A serious fault while the barrier is going
        // down leaves the whole sequence at once, straight to fail-safe.
        state securing {
            entry;
                then warnLights;
            state warnLights;
            state bell;
            state barrierDown;
            transition first warnLights accept after 0.4 [s] then bell;
            transition first bell accept after 0.4 [s] then barrierDown;
            transition first barrierDown
                accept fault : BarrierFault
                if fault.severity >= 2
                then failSafe;
            transition first barrierDown accept after 0.7 [s] then done;
        }

        // Two things side by side: the bell rings out, and the crossing waits for
        // the train to pass. Both must finish before it opens.
        state closed parallel {
            state bellCycle {
                entry;
                    then ringing;
                state ringing;
                state quiet;
                transition first ringing accept after 1.0 [s] then quiet;
                transition first quiet accept after 0.5 [s] then done;
            }
            state passage {
                entry;
                    then waiting;
                state waiting;
                transition first waiting accept TrainPassed via commPort then done;
            }
        }

        state opening {
            entry;
                then barrierUp;
            state barrierUp;
            state lightsOff;
            transition first barrierUp accept after 0.7 [s] then lightsOff;
            transition first lightsOff accept after 0.4 [s] then done;
        }

        // The fault is counted here, on entry, so both ways into fail-safe count it.
        // (The nested states could not do it: they cannot see the attributes.)
        state failSafe {
            entry assign faults := faults + 1;
        }

        transition first open accept TrainApproaching via commPort then securing;
        transition first securing then closed;

        // Bell done and train passed: open.
        transition first closed then opening;
        // Fully open: count the train and tell the test.
        transition first opening
            do action {
                assign trainsPassed := trainsPassed + 1;
                send new Reopened() via commPort;
            }
            then open;

        // Any barrier fault while closed: fail-safe.
        transition first closed accept BarrierFault then failSafe;

        // Only an operator reset leaves fail-safe.
        transition first failSafe accept Reset then open;
    }

    // The test: a train approaches at 0.3 s and has passed at 4 s. Expect Reopened
    // back. If it does not come within 10 s, the test fails.
    state def LevelCrossingTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then sendApproach;
        state sendApproach;
        state sendPassed;
        state reopenWait;
        state fail {
            entry assign verdict := 1;
        }

        // 0.3 s: a train approaches.
        transition first sendApproach
            accept after 0.3 [s]
            do send new TrainApproaching() via commPort
            then sendPassed;
        // 4 s: the train has passed.
        transition first sendPassed
            accept after 3.7 [s]
            do send new TrainPassed() via commPort
            then reopenWait;
        transition first reopenWait accept Reopened via commPort then done;
        transition first reopenWait accept after 10.0 [s] then fail;
        transition first fail then done;
    }

    part def LevelCrossing       { port commPort; exhibit state : LevelCrossingBehavior; }
    part def LevelCrossingTester { port commPort; exhibit state : LevelCrossingTest; }

    part levelCrossingSystem {
        part plant : LevelCrossing;
        part tb    : LevelCrossingTester;
        interface plant.commPort to tb.commPort;
    }
}
