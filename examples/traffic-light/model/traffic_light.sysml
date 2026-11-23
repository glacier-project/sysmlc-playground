// A traffic light: red for 4 s, green for 6 s, yellow for 2 s. A pedestrian
// pressing the button during green cuts the green short.
package TrafficLight {
    private import ScalarValues::*;
    private import SI::*;
    private import ISQ::DurationValue;

    enum def LightColor :> String {
        enum red = "red";
        enum green = "green";
        enum yellow = "yellow";
    }

    item def PedestrianRequest;
    // Sent when a pedestrian request ends the green, so the test can see it.
    item def WalkOn;

    state def TrafficLightBehavior {
        attribute color : LightColor := LightColor::red;
        attribute requested : Boolean := false;

        port commPort;

        entry;
            then showRed;

        state showRed {
            entry action {
                assign color := LightColor::red;
                assign requested := false;
            }
        }
        state showGreen {
            entry assign color := LightColor::green;
        }
        // A state the light only passes through: it sends WalkOn and goes on to
        // yellow at once. Sending WalkOn here, one step after the request, gives the
        // test time to be ready for it.
        state walkRequest;
        state showYellow {
            entry assign color := LightColor::yellow;
        }

        transition first showRed accept after 4 [s] then showGreen;
        transition first showGreen
            accept PedestrianRequest via commPort
            do assign requested := true
            then walkRequest;
        transition first walkRequest
            do send new WalkOn() via commPort
            then showYellow;
        transition first showGreen accept after 6 [s] then showYellow;
        transition first showYellow accept after 2 [s] then showRed;
    }

    // The test: at 5 s, while the light is green, press the button and expect WalkOn
    // back. If it does not come within 15 s, the test fails.
    state def TrafficLightTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then waitGreen;
        state waitGreen;
        // The request is sent on entry, so this state is already active when the
        // answer comes back.
        state walkWait {
            entry send new PedestrianRequest() via commPort;
        }
        state fail {
            entry assign verdict := 1;
        }

        transition first waitGreen accept after 5.0 [s] then walkWait;
        transition first walkWait accept WalkOn via commPort then done;
        transition first walkWait accept after 15.0 [s] then fail;
        transition first fail then done;
    }

    part def TrafficLight       { port commPort; exhibit state : TrafficLightBehavior; }
    part def TrafficLightTester { port commPort; exhibit state : TrafficLightTest; }

    part trafficLightSystem {
        part plant : TrafficLight;
        part tb    : TrafficLightTester;
        interface plant.commPort to tb.commPort;
    }
}
