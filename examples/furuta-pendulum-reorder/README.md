# Furuta pendulum, one transition moved

The [Furuta pendulum](../furuta-pendulum) (nondeterministic model) with one change in
[`model/furuta_pendulum.sysml`](model/furuta_pendulum.sysml): the unguarded transition of
`catching`, the one that just applies the catch torque, now comes before the two guarded
ones.

Both orders are valid SysML. Rosetta makes declaration order the answer, so here the
unguarded transition always wins. Rosetta even drops the two transitions that can no longer
fire.

```bash
./run-rosetta-python
./run-rosetta-c
./run-rosetta-uc
./run-quake
```

```
[ 0.00 s] entered Controller.swingUp
[ 1.05 s] entered Controller.catching
    assert self.verdict == 0, "SysML constraint violated: … testPassed …"
```

The pendulum is held up, but the controller never leaves `catching` and never reports
`Balanced`, so the test inside the model fails after 15 s (exit status 1).
