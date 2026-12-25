# The Great Egg Hunt

**Save the farm!** In this fast-paced arcade game, your mission is to collect fresh eggs from the field and deliver them to the baskets in the corners of the farm. But be careful — the chickens are protective and won't make it easy for you!

<img width="991" height="768" alt="ksnip_20260425-211017_result" src="https://github.com/user-attachments/assets/0d6b70b7-9901-4b6b-abfc-307aa8806d2f" />

## Features

- **Dynamic Farm Life**: Chickens move around the field, laying eggs and periodically sitting on them to hatch new chicks, increasing the chaos as the level progresses.
- **Egg Evolution**: Eggs aren't just collectibles. Fresh eggs can turn rotten over time, becoming obstacles that block both the player and the chickens.
- **Campaign Mode**: Progress through 10 increasingly difficult levels, each with more chickens to dodge and more eggs to collect.
- **Corner-Based HUD**: Keep track of your mission status with zero-padded countdowns in each corner of the screen, showing exactly how many eggs are needed for each basket.
- **Celebratory Atmosphere**: Enjoy fluid character movement, celebratory victory animations with blinking chickens, and a clean terminal-based interface.

## Project Structure

- `src/`: Source code directory.
- `bin/`: Build artifacts directory (binaries).
- `obj/`: Object files.
- `the_great_egg_hunt.gpr`: GNAT project file.

## Prerequisites

- GNAT Ada Compiler 14.2
- `gprbuild` 2025.0.0
- `ncursesada` library (Terminal_Interface.Curses)
- Docker (optional, for the `make build` and `make test` workflow)

The Docker dev image and CI use Debian 13 (`trixie`) with GNAT 14.2,
`gprbuild` 2025.0.0, and `libncursesada-dev` 6.3. `scripts/check-toolchain.sh`
verifies these versions in CI.

## Building

To build the project, use the following command from the root directory:

```bash
gprbuild -P the_great_egg_hunt.gpr
```

This will create:

- The executable file at `bin/the_great_egghunt`.
- Intermediate object files in `obj/`.

### Building with Docker

If GNAT is not installed locally, build the game inside the Docker image (requires Docker):

```bash
make build
```

## Testing

Tests live in `tests/` and use a small custom runner (`tests/test_support`). The test project is `tests/tests.gpr`; test suites cover pure game logic and do not need an interactive terminal or ncurses.

The simplest way to build and run all tests (requires Docker):

```bash
make test
```

`make test` builds the Docker image, compiles `tests/tests.gpr`, and runs every `bin/test_*` executable. It exits with a non-zero status if any test fails.

Other helper targets:

```bash
make image   # build the Docker image
make build   # build the game inside Docker
make clean   # remove obj/ and bin/
```

To run the tests directly with a local GNAT toolchain:

```bash
gprbuild -P tests/tests.gpr
for test_bin in bin/test_*; do "$test_bin" || exit 1; done
```

GitHub Actions (`.github/workflows/ci.yml`) runs on pushes and pull requests in
the same Debian trixie container as Docker. The `test` job builds
`tests/tests.gpr` and runs every `bin/test_*`; the `build` job compiles the game.
The release workflow uses the same container and toolchain.

## Running

Run the game using:

```bash
./bin/the_great_egghunt
```

## Gameplay

- **Level Selection**: Start the journey by choosing any of the 10 difficulty levels using **UP/DOWN** and **ENTER**.
- **Controls**:
  - Move: `W`, `A`, `S`, `D` or **Arrow Keys**.
  - Quit: `Q`
- **Mission**: Collect fresh eggs from the field and safely deliver them to any of the four corner baskets (`U`).
- **Mission Progress**: Watch the **Corner HUD** (White on Blue). Each corner shows the eggs required for that specific basket.
- **Success**: Once all baskets are filled, the level is complete! Watch the chickens celebrate (blink) during the victory pause, then press **R** to move to the next area of the farm.
- **Egg Types**:
  - **White ('o')**: Fresh eggs! Pick them up to deliver.
  - **Green ('*')**: Rotten eggs. These are **obstacles** that block both you and the chickens.
- **Chicken Behavior**:
  - **Moving ('C')**: Standard state, don't let them touch you!
  - **Incubating ('S')**: A chicken has found a fresh egg and is sitting on it. After a delay, there's a 40% chance of a new chicken hatching.
- **Egg Lifecycle**: Fresh eggs eventually disappear (70%) or turn rotten (30%). While a chicken is sitting on them, they stay fresh.
