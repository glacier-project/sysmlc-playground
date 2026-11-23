package TrainDoorRetime {
    private import ScalarValues::*;
    private import SI::*;

    item def Motion;
    item def OpenRequest;
    item def CloseRequest;
    item def Opened;

    // The door refuses to open within 1 s of detected motion (2 s in ../train-door).
    state def DoorBehavior {
        port commPort;
        entry; then closed;

        state closed;
        state opened { entry send new Opened() via commPort; }
        state blocked;

        transition first closed  accept OpenRequest  via commPort then opened;
        transition first closed  accept Motion       via commPort then blocked;
        transition first opened  accept CloseRequest via commPort then closed;
        transition first opened  accept Motion       via commPort then blocked;
        transition first blocked accept Motion       via commPort then blocked;
        transition first blocked accept after 1 [s] then closed;     // was 2 [s]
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
