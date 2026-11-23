# Furuta pendulum

Furuta pendulum from the
[LF playground](https://github.com/lf-lang/playground-lingua-franca), written in SysML v2.
A simulated plant, a controller with three modes (`swingUp`, `catching`, `stabilizing`)
and a `Monitor` part that is the test: it passes when the controller reports `Balanced`,
and fails after 15 s otherwise.

- [`model/nondeterministic`](model/nondeterministic): three transitions in `catching`
  accept the same reading and their guards can overlap. Rosetta turns them into one
  reaction with a first-match `if / elif` in declaration order. The physics is inside the
  model, as Python `rep` bodies of `calc def`s.
- [`model/deterministic`](model/deterministic): the same controller with complementary
  guards. The physics comes from the C files in [`physics/`](physics).

```bash
./run       # the nondeterministic model on Python
./run-c     # the deterministic model on C
```

The pendulum prints every physics step, so the scripts show only the controller's mode
changes:

```
[ 0.00 s] entered Controller.swingUp
[ 1.05 s] entered Controller.catching
[ 2.52 s] entered Controller.stabilizing
```

On C the controller switches to `stabilizing` after the same 505 physics steps of 5 ms
(2.52 s). Both pass (exit status 0).

To see what happens when one transition moves, go to
[`../furuta-pendulum-reorder`](../furuta-pendulum-reorder).

Note: The controller's constants are tuned for starting with θ = −π. If the 
pedulum starts with a different angle, the controller may not be able to swing it up.
