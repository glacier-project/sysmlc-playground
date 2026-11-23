# Rosetta playground: SysML v2 to Lingua Franca

Example from the talk *From SysML v2 to Lingua Franca: Compiling System Models
into Modal Reactors with Rosetta* (Lingua Franca community, 25 November 2026), ready
to run.

[Rosetta](https://github.com/glacier-project/sysmlc-rosetta) compiles SysML v2 state
machines and parts into Lingua Franca (LF) modal reactors, for Python, C and
reactor-uc. Each example also holds the LF that Rosetta generated, in `generated/`, so you
can read it without running anything.

## Setup

Prerequisites:

- [`lfc` 0.13](https://github.com/lf-lang/lingua-franca/releases/tag/v0.13.0) and CMake.
- For reactor-uc: [reactor-uc](https://github.com/lf-lang/reactor-uc/tree/micromode) on
  branch `micromode`, with `REACTOR_UC_PATH` set to it. Build its compiler once with
  `$REACTOR_UC_PATH/ulf/bin/ulfc-dev --version`.
- To regenerate the LF from the SysML:
  - [uv](https://docs.astral.sh/uv/): `uv sync` installs sysmlc with Rosetta, at the versions
    pinned in [`pyproject.toml`](pyproject.toml), into `.venv`;
  - a Syside licence key in `SYSIDE_LICENSE_KEY`. Syside offers a **free academic licence**
    for education and research: [sensmetry.com/plans](https://sensmetry.com/plans/).

  Without a key, the scripts run the LF that is already in `generated/`.

```bash
export REACTOR_UC_PATH=~/reactor-uc
uv sync                           # optional, to regenerate
export SYSIDE_LICENSE_KEY=…       # optional, to regenerate
./check_env.sh                    # says what is missing
```

**Codespace:** open this repository in GitHub Codespaces (Code → Codespaces → Create).
Add your key as the `SYSIDE_LICENSE_KEY` Codespaces secret.

## Run an example

Every example is a folder in [`examples/`](examples):

```bash
cd examples/train-door
./run        # Python
./run-c      # C
./run-uc     # reactor-uc
./run-esp32  # reactor-uc for ESP32
```

Each script does three steps, each with a comment: Rosetta turns `model/` into LF in
`generated/` (only with a SysIDE key), the LF compiler builds the program, and the program runs.
The build output goes to a log next to the LF, shown only when something fails. The models
carry their own test, so a script ends with exit status 0 when the test passes. Change the
model, `./run` again, and compare with `git diff`.

| Example | Scripts | What it shows |
| --- | --- | --- |
| [train-door](examples/train-door) | `run`, `run-c`, `run-uc` | The talk's running example: refuse to open within 2 s of motion, with its test in the model. |
| [train-door-retime](examples/train-door-retime) | `run` | The same door blocked for 1 s: the request at 1.5 s is still refused. |
| [furuta-pendulum](examples/furuta-pendulum) | `run`, `run-c` | Furuta pendulum in SysML v2. Overlapping transitions become a first-match chain. |
| [furuta-pendulum-reorder](examples/furuta-pendulum-reorder) | `run` | One transition moved: the pendulum never stabilizes and the test fails. |
| [train-door-esp32](examples/train-door-esp32) | `run-uc`, `run-esp32` | The door with a lamp behind a board function: printed here, an RGB LED on an ESP32-C6. |
| [traffic-light](examples/traffic-light), [stopwatch](examples/stopwatch), [thermostat](examples/thermostat), [vending-machine](examples/vending-machine), [microwave](examples/microwave) | `run` | Small models from the paper's evaluation, one construct each. |
| [milling-workcell](examples/milling-workcell), [batch-reactor](examples/batch-reactor), [charging-station](examples/charging-station), [level-crossing](examples/level-crossing) | `run` | The paper's case studies: nesting, parallel regions, cross-level priority, deep exit. |

## Editing the models in VS Code

Install the Syside extension (`sensmetry.syside-modeler`). [`lib/`](lib)
holds the small SysML libraries that `sysmlc` adds when it compiles (for example
`FixedWidthScalarValues::uint8`), so the editor resolves them too. Every model declares its
own top-level package, so the whole folder checks without errors.

## License

BSD 2-Clause, see [`LICENSE`](LICENSE).
