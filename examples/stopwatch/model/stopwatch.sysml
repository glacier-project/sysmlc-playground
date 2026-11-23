// A stopwatch: start, stop, reset, and a counter that goes up once a second
// while it runs.
package Stopwatch {
    private import ScalarValues::*;
    private import SI::*;
    private import ISQ::DurationValue;

    item def StartCmd;
    item def StopCmd;
    item def ResetCmd;
    // Sent when the stopwatch stops, so the test can see it.
    item def Stopped;

    state def StopwatchBehavior {
        attribute elapsed : Integer := 0;

        port commPort;

        entry;
            then stopped;

        state stopped;
        state running;

        transition first stopped accept StartCmd via commPort then running;
        // One second passed: count it. Going back into `running` restarts the timer.
        transition first running
            accept after 1 [s]
            do assign elapsed := elapsed + 1
            then running;
        // Stop, and tell the test.
        transition first running
            accept StopCmd via commPort
            do send new Stopped() via commPort
            then stopped;
        transition first stopped
            accept ResetCmd
            do assign elapsed := 0
            then stopped;
    }

    // The test: start the stopwatch at 0.1 s, stop it at 3.5 s, and expect Stopped
    // back. If it does not come within 10 s, the test fails.
    state def StopwatchTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then starting;
        state starting;
        state runningWait;
        // StopCmd is sent on entry, so this state is already active when the
        // answer comes back.
        state stopWait {
            entry send new StopCmd() via commPort;
        }
        state fail {
            entry assign verdict := 1;
        }

        transition first starting
            accept after 0.1 [s]
            do send new StartCmd() via commPort
            then runningWait;
        transition first runningWait accept after 3.4 [s] then stopWait;
        transition first stopWait accept Stopped via commPort then done;
        transition first stopWait accept after 10.0 [s] then fail;
        transition first fail then done;
    }

    part def Stopwatch       { port commPort; exhibit state : StopwatchBehavior; }
    part def StopwatchTester { port commPort; exhibit state : StopwatchTest; }

    part stopwatchSystem {
        part plant : Stopwatch;
        part tb    : StopwatchTester;
        interface plant.commPort to tb.commPort;
    }
}
