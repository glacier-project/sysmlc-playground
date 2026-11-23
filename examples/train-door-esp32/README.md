# Train door on an ESP32-C6: from model to firmware

The train door again, in [`model/train_door.sysml`](model/train_door.sysml), now with a
lamp. Each state calls a board function:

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

The model does not say how a lamp works. One C file per board does:
[`boards/lamp_posix.c`](boards/lamp_posix.c) prints it, and
[`boards/lamp_esp32.c`](boards/lamp_esp32.c) drives the ESP32-C6's RGB LED.

## On this machine

`./run-uc` generates the door and its tester into [`generated/uc`](generated/uc), builds it
with CMake and reactor-uc, and runs it:

```
LAMP off
LAMP red
LAMP off
LAMP green
```

Closed, blocked by motion at 0.5 s, closed again at 2.5 s, opened at 3.0 s, and the test
in the model passes (exit status 0). reactor-uc allocates nothing at run time.

## On an ESP32-C6

Flashing needs USB, so this runs on a laptop, not in a Codespace.
Here Rosetta generates the door alone, without the tester (`-e TrainDoorBoard::DoorBehavior`),
into [`esp32/src`](esp32/src). [`esp32/Main.ulf`](esp32/Main.ulf) wires it to the board: the
BOOT button is the `OpenRequest`, and a timer moves the train every 8 s.

You need ESP-IDF v5.5.1 with `led_strip`, as in
[lf-esp-idf-uc-template](https://github.com/lf-lang/lf-esp-idf-uc-template) (once:
clone it with `--recursive` to `~/esp-template`, then `~/esp-template/esp-idf/install.sh esp32c6`).

```bash
. ~/esp-template/esp-idf/export.sh     # once per terminal
./run-esp32
```

This generates the door, builds the firmware, flashes the board and shows its serial log.
Press BOOT: the LED turns green. When the train moves, the
LED is red for 2 s and BOOT is ignored.

The board also prints what happens on its serial port:

```
[ 0.04 s] LAMP off (closed)
[ 2.71 s] open request (BOOT button)
[ 2.71 s] LAMP green (opened)
[ 4.04 s] train moving
[ 4.04 s] LAMP red (blocked)
[ 6.04 s] LAMP off (closed)
```

To show the log again without rebuilding or flashing: `ninja -C esp32/build monitor`
(Ctrl+] to quit). Opening the monitor resets the board, so the log starts from 0 s.

**On WSL**, the board must first be attached to Linux. In PowerShell on Windows, once
`usbipd bind --busid <BUSID>` has been run as administrator (see `usbipd list`):

```powershell
usbipd attach --wsl --busid <BUSID>
```

Then `ls /dev/ttyACM*` shows the board. Unplugging the board detaches it.
