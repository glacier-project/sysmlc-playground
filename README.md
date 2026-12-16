# SysMLC Playground

Run a SysML v2 model with [Quake](https://github.com/glacier-project/sysmlc-quake)
or compile it to Lingua Franca (LF) with
[Rosetta](https://github.com/glacier-project/sysmlc-rosetta).
Start with the [train door](examples/train-door) to compare the same test across
a statechart simulation, Python, C and reactor-uc.

The examples build on [Rosetta Playground](https://github.com/sbgaia/rosetta-playground)
from the talk *From SysML v2 to Lingua Franca: Compiling System Models
into Modal Reactors with Rosetta* (25 November 2026).

## Setup

Open the repository in a VS Code Dev Container or GitHub Codespaces to install
the host tools automatically. The [ESP32 hardware demo](examples/train-door-esp32)
requires a local ESP-IDF installation and a board.

The Dev Container targets only `linux/amd64` because the pinned Syside version
does not provide a Linux ARM64 build. On Apple Silicon, Docker needs x86-64
emulation, which can slow down builds.

Without a Syside key, the scripts run the bundled YAML or build the bundled
LF programs. To include edits to SysML or external C files, set
`SYSIDE_LICENSE_KEY` in the container environment or as a Codespaces secret
and rerun the script.

For a local installation:

- Install [uv](https://docs.astral.sh/uv/) and run `uv sync --locked` from
  the repository root. This is enough to run the Quake examples.
- To regenerate artifacts after editing SysML, export `SYSIDE_LICENSE_KEY`
  with your [Syside licence](https://sensmetry.com/plans/).
- Rosetta Python, C and reactor-uc need a C compiler, CMake and Java 17 or newer.
  The container uses JDK 17.
  For Python and C, install [`lfc` 0.13](https://github.com/lf-lang/lingua-franca/releases/tag/v0.13.0).
- For reactor-uc, use the [same revision as the container](https://github.com/lf-lang/reactor-uc/tree/344d5b26a1fd090e85c49fcc224a8fb000dac619)
  with its submodules. Set `REACTOR_UC_PATH` to the checkout and build its
  compiler once using
  `$REACTOR_UC_PATH/ulf/bin/ulfc-dev --version`.

Run `./check_env.sh --quake` to check just the Quake prerequisites or
`./check_env.sh` for the full host toolchain. ESP32 hardware is optional.

## Run an example

```bash
cd examples/train-door
./run-rosetta-python
./run-rosetta-c
./run-rosetta-uc
./run-quake
```

The door should ignore the first request and open on the second at 3 s.
See the [train-door tutorial](examples/train-door) for the expected output
and an exercise that deliberately breaks the test.

All 13 examples below have the same four scripts. You can also run them
by path, for example `./examples/train-door/run-quake` from the repository
root. Both C targets run on your computer. The Python trace shows simulated
times, while the native traces highlight state changes.

| Example | What it shows |
| --- | --- |
| [train-door](examples/train-door) | The talk's running example: refuse to open within 2 s of motion, with its test in the model. |
| [train-door-retime](examples/train-door-retime) | The timer and request coincide at 1.5 s. Quake opens early and fails the test. Rosetta passes. |
| [furuta-pendulum](examples/furuta-pendulum) | Pass `deterministic` or `nondeterministic` to any script to compare complementary and overlapping guards. |
| [furuta-pendulum-reorder](examples/furuta-pendulum-reorder) | One transition moved: the pendulum never stabilizes and the test fails. |
| [traffic-light](examples/traffic-light), [stopwatch](examples/stopwatch), [thermostat](examples/thermostat), [vending-machine](examples/vending-machine), [microwave](examples/microwave) | Small models from the paper's evaluation, one construct each. |
| [milling-workcell](examples/milling-workcell), [batch-reactor](examples/batch-reactor), [charging-station](examples/charging-station), [level-crossing](examples/level-crossing) | The paper's case studies: nesting, parallel regions, cross-level priority, deep exit. |

### Hardware integration

The separate [ESP32-C6 demo](examples/train-door-esp32) connects the door
to a lamp. Run `./run-rosetta-uc` to print the lamp colors locally.
With ESP-IDF and a connected board, `./run-rosetta-esp32` builds and
flashes the firmware.

## Editing the models in VS Code

Install the Syside extension (`sensmetry.syside-modeler`). [`lib/`](lib)
holds the small SysML libraries that `sysmlc` adds when it compiles (for example
`FixedWidthScalarValues::uint8`), so the editor resolves them too. Every model declares its
own top-level package, so the whole folder checks without errors.

## License

BSD 2-Clause, see [`LICENSE`](LICENSE).
