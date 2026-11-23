// A microwave, to show nested and parallel states.
package Microwave {
    private import ScalarValues::*;
    private import SI::*;

    item def StartCmd;
    item def PauseCmd;
    item def ResumeCmd;
    item def DoorOpen;
    item def Finished;

    // `cooking` contains `heating`, where the heater and the turntable run side by
    // side. Cooking is over when both have finished.
    //
    // The nested states do not use attributes of the machine: Rosetta turns each
    // nested state into its own reactor, and a reactor cannot see its parent's
    // attributes.
    state def MicrowaveBehavior {
        port commPort;

        entry;
            then idle;

        state idle;

        state cooking {
            entry;
                then heating;

            state heating parallel {
                state heater {
                    entry;
                        then warming;
                    state warming;
                    transition first warming accept after 0.4 [s] then done;
                }
                state turntable {
                    entry;
                        then rotating;
                    state rotating;
                    transition first rotating accept after 0.6 [s] then done;
                }
            }

            state paused;

            // Pause stops both the heater and the turntable. Resuming enters `heating`
            // again, which starts both from the beginning.
            transition first heating accept PauseCmd then paused;
            transition first paused accept ResumeCmd then heating;
            // Heater and turntable both finished: cooking is done.
            transition first heating then done;
        }

        transition first idle accept StartCmd via commPort then cooking;
        // Opening the door stops cooking, whatever it is doing.
        transition first cooking accept DoorOpen then idle;
        // Cooking is done: tell the test and go back to idle.
        transition first cooking do send new Finished() via commPort then idle;
    }

    // The test: start the microwave at 0.1 s and expect Finished within 5 s.
    // Cooking takes 0.6 s.
    state def MicrowaveTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then starting;
        state starting;
        state cookingWait;
        state fail {
            entry assign verdict := 1;
        }

        transition first starting
            accept after 0.1 [s]
            do send new StartCmd() via commPort
            then cookingWait;
        transition first cookingWait accept Finished via commPort then done;
        transition first cookingWait accept after 5.0 [s] then fail;
        transition first fail then done;
    }

    part def Microwave       { port commPort; exhibit state : MicrowaveBehavior; }
    part def MicrowaveTester { port commPort; exhibit state : MicrowaveTest; }

    part microwaveSystem {
        part plant : Microwave;
        part tb    : MicrowaveTester;
        interface plant.commPort to tb.commPort;
    }
}
