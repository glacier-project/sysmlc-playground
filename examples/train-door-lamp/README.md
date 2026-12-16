# Train door with a lamp

The train door again, in [`model/train_door.sysml`](model/train_door.sysml), now with a
lamp. Each state calls a C function when the door enters it.

```sysml
package Board {
    calc def setLamp { in mask : Integer; return : Integer; }   // off 0, red 1, green 2
}
state opened {
    entry action {
        assign lamp := Board::setLamp(2);                     // green
        send new Opened() via commPort;
    }
}
```

The C function in [`boards/lamp_posix.c`](boards/lamp_posix.c) prints the
lamp color whenever the door changes state.

`./run-rosetta-uc` builds the door and its tester from [`generated/rosetta/uc`](generated/rosetta/uc)
with CMake and reactor-uc. The program prints the lamp colors in order.

```
LAMP off
LAMP red
LAMP off
LAMP green
```

Closed, blocked by motion at 0.5 s, closed again at 2.5 s, opened at 3.0 s, and the test
in the model passes (exit status 0). reactor-uc allocates nothing at run time.
