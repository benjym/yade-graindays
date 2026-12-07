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

Download and unzip the [GrainDays examples from GitLab](https://gitlab.com/klausthoeni/graindays-examples/-/archive/7cc344e71e2167fb51712a122d77d5b1d3b7f8e8/graindays-examples-7cc344e71e2167fb51712a122d77d5b1d3b7f8e8.zip). This snapshot contains the files used for the workshop validation.

Open a terminal in the extracted `example01` folder to run the bouncing ball example.

```sh
yade example01_bouncingball.py
```

Run each script from its own folder so it can find its input files and keep its outputs together. The controller and viewer use macOS's native Cocoa windowing. The program also accepts `-n` for running a script without a window. Help links open in the system browser.

See [the validation report](VALIDATION.md) for results for examples 1–7 and the status of Example 8.

The bottle bundles the VTK libraries used by YADE. Homebrew installs shared dependencies such as Qt Base, Python and Boost. The calibration scripts in the advanced example have a separate GrainLearning environment.

## Build information

See [BUILD.md](BUILD.md) for the source versions, patch, and packaging process used for releases.
