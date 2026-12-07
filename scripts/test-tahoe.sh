#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_root="${RUNNER_TEMP:?}/graindays-tahoe"
bottle="$build_root/dist/yade--2026.1.0.1.arm64_tahoe.bottle.tar.gz"
brew uninstall graindays-ci/bottle/yade
brew trust --formula graindays-ci/bottle/yade
brew install "$bottle"
brew test graindays-ci/bottle/yade
brew info --json=v2 graindays-ci/bottle/yade | jq -e '.formulae[0].installed | any(.poured_from_bottle == true)'

run_dir="$build_root/test-output"
mkdir -p "$run_dir"/{config,ipython,matplotlib}
cd "$run_dir"
export XDG_CONFIG_HOME="$run_dir/config" IPYTHONDIR="$run_dir/ipython" MPLCONFIGDIR="$run_dir/matplotlib"
export PYTHONFAULTHANDLER=1 PYTHONUNBUFFERED=1 YADE_NO_REMOTE=1
unset DISPLAY WAYLAND_DISPLAY
yade="$(brew --prefix graindays-ci/bottle/yade)/bin/yade"
"$yade" -n -x "$repo_dir/scripts/smoke-vtk.py" | tee vtk.log
"$(brew --prefix vtk)/bin/vtkpython" "$repo_dir/scripts/read-vtk.py" | tee -a vtk.log
"$yade" -n -x "$repo_dir/scripts/smoke-mechanics.py" | tee mechanics.log
QT_QPA_PLATFORM=cocoa "$yade" -x "$repo_dir/scripts/smoke-cocoa.py" 2>&1 | tee cocoa.log
grep -q 'YADE_COCOA_OK' cocoa.log
grep -q 'YADE_VTK_READ_OK' vtk.log
grep -q 'YADE_SMOKE_OK steps=10000' mechanics.log
