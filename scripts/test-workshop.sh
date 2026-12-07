#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
workshop="${RUNNER_TEMP:?}/graindays-workshop"
examples_commit=7cc344e71e2167fb51712a122d77d5b1d3b7f8e8
prefix="$(brew --prefix)/opt/yade"
yade="$prefix/bin/yade"
python="$(brew --prefix python@3.15)/bin/python3.15"

git init -q "$workshop"
git -C "$workshop" fetch --depth=1 https://gitlab.com/klausthoeni/graindays-examples.git "$examples_commit"
git -C "$workshop" checkout -q --detach FETCH_HEAD
mkdir -p "$workshop"/{cocoa,config,ipython,matplotlib}
export XDG_CONFIG_HOME="$workshop/config" IPYTHONDIR="$workshop/ipython" MPLCONFIGDIR="$workshop/matplotlib"
export PYTHONFAULTHANDLER=1 PYTHONUNBUFFERED=1
export YADE_NO_REMOTE=1
unset DISPLAY WAYLAND_DISPLAY

cp -R "$workshop/example01" "$workshop/cocoa/interactive"
(
  cd "$workshop/cocoa/interactive"
  "$repo_dir/scripts/test-interactive-yade.exp" "$yade" example01_bouncingball.py
)

for number in 01 02 03 04 05 06 07; do
  cp -R "$workshop/example$number" "$workshop/cocoa/"
  (
    cd "$workshop/cocoa/example$number"
    scripts=(example"$number"*.py)
    script="${scripts[0]}"
    echo "::group::Example $number - Cocoa"
    QT_QPA_PLATFORM=cocoa "$yade" -x "$repo_dir/scripts/workshop-cocoa.py" "$script" 2>&1 | tee cocoa.log
    grep -q '^GRAINDAYS_COCOA_OK' cocoa.log
    echo '::endgroup::'

    cd "$workshop/example$number"
    echo "::group::Example $number - headless"
    export MPLBACKEND=Agg
    if [[ "$number" == 04 ]]; then
      export PYTHONPATH="$prefix/libexec/python"
      "$python" generateTable.py
      env -u YADE_NO_REMOTE "$prefix/bin/yade-batch" -j2 --job-threads=1 --plot-update=0 --disable-pynotify \
        --executable="$yade" parameters.table "$script"
      "$python" generatePlot.py
      outputs=(data/*.txt.bz2)
      test "${#outputs[@]}" -eq 18
    else
      unset NITER
      case "$number" in
        05) export NITER=3000 ;;
        06|07) export NITER=7500 ;;
      esac
      "$yade" -n -x "$script"
    fi

    case "$number" in
      01)
        test -s example01_data.txt.bz2
        test -s example01_plot.png
        ;;
      02|03)
        test -s "data/example$number.txt.gz"
        test -s "example${number}_plot.png"
        ;;
      04)
        test -s Figure_1E+06.png
        test -s Figure_1E+07.png
        ;;
      05|06|07)
        test -s simulation_final.yade.gz
        if [[ "$number" != 05 ]]; then
          meshes=(paraview/*.vtu)
          test -s "${meshes[0]}"
        fi
        ;;
    esac
    echo '::endgroup::'
    printf 'Example %s passed Cocoa and headless checks\n' "$number"
  )
done
