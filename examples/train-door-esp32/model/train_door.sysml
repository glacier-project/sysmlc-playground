package TrainDoorBoard {
    private import ScalarValues::*;
    private import SI::*;

    // The edge of the board: one external function shows the door state on a lamp.
    // Each platform has its own C file for it (boards/lamp_posix.c, boards/lamp_esp32.c).
    // A calc def can only be called inside an expression, so it returns the mask.
    package Board {
        calc def setLamp { in mask : Integer; return : Integer; }   // off 0, red 1, green 2
    }

    item def Motion;
    item def OpenRequest;
    item def CloseRequest;
    item def Opened;

    // The door refuses to open within 2 s of detected motion. The lamp shows its state.
    state def DoorBehavior {
        port commPort;
        attribute lamp : Integer := 0;
        entry; then closed;

        state closed  { entry assign lamp := Board::setLamp(0); }    // off
        state opened {
            entry action {
                assign lamp := Board::setLamp(2);                     // green
                send new Opened() via commPort;
            }
        }
        state blocked { entry assign lamp := Board::setLamp(1); }    // red

        transition first closed  accept OpenRequest  via commPort then opened;
        transition first closed  accept Motion       via commPort then blocked;
        transition first opened  accept CloseRequest via commPort then closed;
        transition first opened  accept Motion       via commPort then blocked;
        transition first blocked accept Motion       via commPort then blocked;
        transition first blocked accept after 2 [s] then closed;
    }

    // The test: motion at 0.5 s, then an open request at 1.5 s that must be refused
    // and one at 3.0 s that must open the door.
    state def TesterBehavior {
        port commPort;
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }
        entry; then waiting;

        state waiting;
        state moved;
        state earlyRequest;
        state lateRequest;
        state fail { entry assign verdict := 1; }

        transition first waiting accept after 0.5 [s]
            do send new Motion() via commPort then moved;
        transition first moved accept after 1 [s]
            do send new OpenRequest() via commPort then earlyRequest;
        transition first earlyRequest accept after 1.5 [s]
            do send new OpenRequest() via commPort then lateRequest;
        transition first earlyRequest accept Opened via commPort then fail;
        transition first lateRequest accept Opened via commPort then done;
        transition first lateRequest accept after 1 [s] then fail;
        transition first fail then done;
    }

    part def Door   { port commPort; exhibit state : DoorBehavior; }
    part def Tester { port commPort; exhibit state : TesterBehavior; }

    part trainDoorSystem {
        part door : Door;
        part tb   : Tester;
        interface door.commPort to tb.commPort;
    }
}
