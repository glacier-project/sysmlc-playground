# Furuta pendulum

Furuta pendulum from the
[LF playground](https://github.com/lf-lang/playground-lingua-franca), written in SysML v2.
A simulated plant, a controller with three modes (`swingUp`, `catching`, `stabilizing`)
and a `Monitor` part that is the test: it passes when the controller reports `Balanced`,
and fails after 15 s otherwise.

- [`model/nondeterministic`](model/nondeterministic): three transitions in `catching`
  accept the same reading and their guards can overlap. The first matching
  transition in declaration order wins.
- [`model/deterministic`](model/deterministic): the same controller with complementary
  guards.

All four scripts accept `deterministic` or `nondeterministic`. For example,
compare `./run-quake deterministic` with `./run-quake nondeterministic`.
With no argument, the scripts use these defaults.

```bash
./run-rosetta-python  # nondeterministic model
./run-rosetta-c       # deterministic model
./run-rosetta-uc      # deterministic model
./run-quake           # nondeterministic model
```

Quake and Rosetta Python use the embedded Python physics for the
nondeterministic model and [external Python](physics/furuta_physics.py)
for the deterministic one. Both native targets use [C](physics/furuta_physics.c).

Rosetta Python shows the controller mode changes.

```
[ 0.00 s] entered Controller.swingUp
[ 1.05 s] entered Controller.catching
[ 2.52 s] entered Controller.stabilizing
```

All eight combinations pass (exit status 0).

To see what happens when one transition moves, go to
[`../furuta-pendulum-reorder`](../furuta-pendulum-reorder).

Note: The controller's constants are tuned for starting with θ = −π. If the
pendulum starts with a different angle, the controller may not be able to swing it up.
