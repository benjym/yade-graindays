# YADE for GrainDays

This Homebrew tap provides the native Qt 6 viewer and VTK export used in the GrainDays exercises. Homebrew selects the bottle for your Apple Silicon Mac. The supported releases are macOS 26 Tahoe and macOS 27.2 or later.

## Install

Install [Homebrew](https://brew.sh/) if needed, download the [workshop Brewfile](https://github.com/benjym/yade-graindays/releases/download/workshop-1/Brewfile), and run in the download folder:

```sh
brew bundle --file=Brewfile --no-upgrade
yade --version
```

For YADE alone, run `brew tap benjym/graindays https://github.com/benjym/yade-graindays.git` and then `brew install benjym/graindays/yade`.

If you installed an earlier workshop bottle, update it before launching the examples.

```sh
brew update
brew upgrade benjym/graindays/yade
```

## Run a workshop example

1. Download the [GrainDays examples ZIP](https://gitlab.com/klausthoeni/graindays-examples/-/archive/7cc344e71e2167fb51712a122d77d5b1d3b7f8e8/graindays-examples-7cc344e71e2167fb51712a122d77d5b1d3b7f8e8.zip) and unzip it in Finder.
2. Open Terminal. Type `cd` followed by a space, drag the extracted `example01` folder into Terminal, and press Return.
3. Run the bouncing ball example.

   ```sh
   yade example01_bouncingball.py
   ```

4. Click **Play** in the YADE Controller to start the simulation.

Run each script from its own folder so it can find its input files and keep its outputs together. To run the bouncing ball without opening windows, use `yade -n -x example01_bouncingball.py`.

See [the validation report](VALIDATION.md) for results for examples 1–7 and the status of Example 8.

The bottle bundles the VTK libraries used by YADE. Homebrew installs shared dependencies such as Qt Base, Python and Boost. The calibration scripts in the advanced example have a separate GrainLearning environment.

## Build information

See [BUILD.md](BUILD.md) for the source versions, patch, and packaging process used for releases.
