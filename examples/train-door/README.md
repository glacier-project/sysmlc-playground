# Train door

A door that refuses to open within 2 s of detected motion, written in SysML v2 in
[`model/train_door.sysml`](model/train_door.sysml). The model also carries its test: a
`Tester` part sends Motion at 0.5 s, an early OpenRequest at 1.5 s that must be refused,
and a late OpenRequest at 3.0 s that must open the door.

```bash
./run-rosetta-python
./run-rosetta-c
./run-rosetta-uc
./run-quake
```

Quake runs the YAML in `generated/quake/`. The Rosetta scripts build and run the LF
programs in `generated/rosetta/`. A passing test returns exit status 0.

## On Python

`./run-rosetta-python` prints every state the two parts enter and leave:

```
[ 0.00 s] entered Door.closed
[ 0.00 s] entered Tester.waiting
[ 0.50 s] entered Tester.moved
[ 0.50 s] entered Door.blocked
[ 1.50 s] entered Tester.earlyRequest
[ 2.50 s] entered Door.closed
[ 3.00 s] entered Door.opened
[ 3.00 s] entered Tester.lateRequest
```

(`exited` lines left out here.) The early request at 1.5 s finds the door `blocked` and is
refused; the late one at 3.0 s opens it.

## On C and reactor-uc

`./run-rosetta-c` and `./run-rosetta-uc` run the same model on reactor-c and on reactor-uc. Same reactors,
same modes, same reactions. Only the reaction bodies and types are spelled in C. Both print
the same state sequence as Python (C prints them as debug messages, so the scripts keep only
those lines).

## Try it

- **Block for 1 s instead of 2 s:** see [`../train-door-retime`](../train-door-retime).
- **Break it:** in `generated/rosetta/python/trainDoorSystem.lf`, add this reaction at the top of
  `mode blocked`, so a blocked door opens on request:

  ```
  reaction(OpenRequest) -> reset(opened) {=
    opened.set()
  =}
  ```

  Then build and run the LF without regenerating it:

  ```bash
  lfc -o generated/rosetta/python generated/rosetta/python/trainDoorSystem.lf
  generated/rosetta/python/bin/trainDoorSystem
  ```

  The door opens at 1.5 s, the Tester enters `fail`, and the assertion inside the model
  ends the run with exit status 1.
- **Add a state:** add a `locked` state entered on a `Lock` signal, `./run-rosetta-python` again, and find
  the new mode and wire in `generated/rosetta/python/trainDoorSystem.lf`.
