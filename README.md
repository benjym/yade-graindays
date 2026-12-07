# YADE for GrainDays

This Homebrew tap provides the native Qt 6 viewer and VTK export used in the GrainDays exercises. Homebrew selects the bottle for your Apple Silicon Mac. The supported releases are macOS 26 Tahoe and macOS 27.2 or later.

## Install

Install [Homebrew](https://brew.sh/) if needed, download the [workshop Brewfile](https://github.com/benjym/yade-graindays/releases/download/workshop-1/Brewfile), and run in the download folder:

```sh
brew bundle --file=Brewfile --no-upgrade
yade --version
```

For YADE alone, run `brew tap benjym/graindays https://github.com/benjym/yade-graindays.git` and then `brew install benjym/graindays/yade`.

## Run a workshop example

Run each script from its own directory so it can find the required input files and keep its outputs together. For example:

```sh
cd graindays-examples/example01
yade example01_bouncingball.py
```

The controller and viewer use macOS's native Cocoa windowing. The program also accepts `-n` for running a script without a window. Help links open in the system browser. Use the example files supplied by the workshop, including the updated slope scripts.

See [the validation report](VALIDATION.md) for results for examples 1–7 and the status of Example 8.

The bottle bundles the VTK libraries used by YADE. Homebrew installs shared dependencies such as Qt Base, Python and Boost. The calibration scripts in the advanced example have a separate GrainLearning environment.

## Build information

See [BUILD.md](BUILD.md) for the source versions, patch, and packaging process used for releases.
