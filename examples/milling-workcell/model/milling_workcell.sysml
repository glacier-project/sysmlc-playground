package MillingWorkcell {
    private import ScalarValues::*;
    private import SI::*;
    private import ISQ::DurationValue;

    enum def CellStatus :> String {
        enum offline = "offline";
        enum standby = "standby";
        enum running = "running";
        enum recovering = "recovering";
        enum failed = "failed";
    }

    item def PowerOn;
    item def StartBatch;
    item def Shutdown;
    item def EStop;
    item def DoorOpened;
    item def DoorClosed;
    item def Reset;
    item def ToolChanged;
    item def VibrationSpike {
        attribute level : Integer;
    }
    item def BatchReport {
        attribute pieces : Integer;
        attribute wear : Real;
    }

    // An automated milling cell. At power on it homes its axes, then machines
    // batches of parts. While a part is machined, the spindle, the coolant and a
    // vibration monitor run side by side. A strong vibration starts a recovery,
    // with a limited number of retries. A worn tool must be changed before the
    // next batch, and opening the door or pressing the emergency stop interrupts
    // the work.
    //
    // The nested states only use signals and timers, never the attributes:
    // Rosetta turns each nested state into its own reactor, which cannot see
    // the attributes of the machine.
    state def MillingWorkcellBehavior {
        port commPort;

        in attribute batchSize : Integer default 4;
        in attribute toolWearLimit : Real default 100.0;
        in attribute wearPerPiece : Real default 7.5;
        in attribute maxRetries : Integer default 3;
        // Written as 2.0, not 2, so that it can also be set to a fraction of a second.
        attribute retryDelay : DurationValue default 2.0 [s];
        attribute produced : Integer := 0;
        attribute faults : Integer := 0;
        attribute services : Integer := 0;
        attribute toolWear : Real := 0.0;
        attribute status : CellStatus := CellStatus::offline;

        assert constraint wearWithinLimit {
            toolWear >= 0.0 and toolWear <= toolWearLimit
        }
        assert constraint countersNonNegative {
            produced >= 0 and faults >= 0 and services >= 0
        }
        assert constraint retriesBounded { faults <= maxRetries }

        entry;
            then cold;

        state cold {
            entry assign status := CellStatus::offline;
        }

        // Home one axis at a time.
        state homing {
            entry;
                then axisX;
            state axisX;
            state axisY;
            state axisZ;
            transition first axisX accept after 0.3 [s] then axisY;
            transition first axisY accept after 0.3 [s] then axisZ;
            transition first axisZ accept after 0.3 [s] then done;
        }

        state ready {
            entry assign status := CellStatus::standby;
        }

        // One pass through `producing` machines one part. The transitions further
        // down repeat it until the batch is complete.
        state producing {
            entry;
                then loadPart;
            state loadPart;
            state machining parallel {
                state spindle {
                    entry;
                        then spinUp;
                    state spinUp;
                    state cutting;
                    transition first spinUp accept after 0.2 [s] then cutting;
                    transition first cutting accept after 1.0 [s] then done;
                }
                state coolant {
                    entry;
                        then priming;
                    state priming;
                    state flowing;
                    transition first priming accept after 0.1 [s] then flowing;
                    transition first flowing accept after 1.0 [s] then done;
                }
                // A strong vibration leaves the machining, and the part, at once
                // and starts the recovery. Otherwise the monitor stops watching
                // after the cut.
                state monitor {
                    entry;
                        then watching;
                    state watching;
                    state tripped;
                    transition first watching
                        accept spike : VibrationSpike
                        if spike.level >= 4
                        then tripped;
                    transition first watching accept after 1.3 [s] then done;
                    transition first tripped then faultRecovery;
                }
            }
            state unloadPart;
            transition first loadPart accept after 0.5 [s] then machining;
            // Spindle, coolant and monitor all finished: unload the part.
            transition first machining then unloadPart;
            transition first unloadPart accept after 0.3 [s] then done;
        }

        state paused;
        state faultRecovery {
            entry action {
                assign status := CellStatus::recovering;
                assign faults := faults + 1;
            }
        }
        state triage;
        state toolService;
        // A state the cell only passes through at the end of a batch, to send the
        // report one step later. Sending it in the same step as the last part
        // would make the LF compiler see a loop: report to the test, test to
        // Shutdown, Shutdown back to the cell.
        state announcing;
        state emergencyStop {
            entry assign status := CellStatus::failed;
        }
        state alarmed {
            entry assign status := CellStatus::failed;
        }

        transition first cold accept PowerOn via commPort then homing;
        transition first homing then ready;

        // Start a batch, unless the tool is worn: then it must be changed first.
        transition first ready
            accept StartBatch via commPort
            if toolWear < toolWearLimit * 0.8
            do assign status := CellStatus::running
            then producing;
        transition first ready
            accept StartBatch via commPort
            if toolWear >= toolWearLimit * 0.8
            then toolService;
        transition first ready accept Shutdown then done;

        // A part is done. Start the next one, or, if the batch is complete, clear
        // the fault count and report.
        transition first producing
            if produced + 1 < batchSize
            do action {
                assign produced := produced + 1;
                assign toolWear := toolWear + wearPerPiece;
            }
            then producing;
        transition first producing
            if produced + 1 >= batchSize
            do action {
                assign produced := produced + 1;
                assign toolWear := toolWear + wearPerPiece;
                assign faults := 0;
            }
            then announcing;
        transition first announcing
            do send new BatchReport(produced, toolWear) via commPort
            then ready;

        // The door and the emergency stop interrupt the batch. The part in progress
        // is lost: after the door closes, machining starts the part again.
        transition first producing accept DoorOpened then paused;
        transition first producing accept EStop then emergencyStop;
        transition first paused accept DoorClosed then producing;
        transition first paused accept EStop then emergencyStop;

        // After a fault, wait, then try again or, with too many faults, raise the
        // alarm.
        transition first faultRecovery accept after retryDelay then triage;
        transition first triage if faults < maxRetries then producing;
        transition first triage if faults >= maxRetries then alarmed;

        transition first toolService
            accept ToolChanged
            do action {
                assign toolWear := 0.0;
                assign services := services + 1;
            }
            then ready;

        // Only a reset gets the cell out of an emergency stop or an alarm.
        transition first emergencyStop
            accept Reset
            do assign faults := 0
            then cold;
        transition first alarmed
            accept Reset
            do assign faults := 0
            then cold;
    }

    // The test: power on at 0.1 s, start a batch at 1.2 s, and expect the batch
    // report within 20 s. A part takes 2.1 s, so the batch of 4 is done at
    // about 9.6 s. The test ends the run when the report arrives, so it never
    // sends Shutdown.
    state def MillingWorkcellTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then powerWait;
        state powerWait;
        state startWait;
        state batchWait;
        state fail {
            entry assign verdict := 1;
        }

        transition first powerWait
            accept after 0.1 [s]
            do send new PowerOn() via commPort
            then startWait;
        transition first startWait
            accept after 1.1 [s]
            do send new StartBatch() via commPort
            then batchWait;
        transition first batchWait accept BatchReport via commPort then done;
        transition first batchWait accept after 20.0 [s] then fail;
        transition first fail then done;
    }

    part def MillingWorkcell       { port commPort; exhibit state : MillingWorkcellBehavior; }
    part def MillingWorkcellTester { port commPort; exhibit state : MillingWorkcellTest; }

    part millingWorkcellSystem {
        part plant : MillingWorkcell;
        part tb    : MillingWorkcellTester;
        interface plant.commPort to tb.commPort;
    }
}
