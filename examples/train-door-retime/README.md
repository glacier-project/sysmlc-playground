# Train door, blocked for 1 s

The [train door](../train-door) with one number changed in
[`model/train_door.sysml`](model/train_door.sysml):

```sysml
transition first blocked accept after 1 [s] then closed;     // was 2 [s]
```

In the generated LF exactly one timer changes. The door now unblocks at 1.5 s, the same
time as the early request. Is the request accepted?

```bash
./run-rosetta-python
./run-rosetta-c
./run-rosetta-uc
./run-quake           # Opens at 1.5 s and fails the test
```

```
[ 1.50 s] exited Door.blocked
[ 1.50 s] entered Door.closed
[ 1.50 s] entered Tester.earlyRequest
[ 3.00 s] entered Door.opened
```

On Rosetta, the request is refused. The door opens only at 3.0 s, and the test passes (exit status 0). At tag
(1.5 s, 0) the request arrives while the door is still in `blocked`, which drops it; the
switch to `closed` takes effect one microstep later.
