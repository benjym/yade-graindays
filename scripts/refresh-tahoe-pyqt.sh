#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_root="${RUNNER_TEMP:?}/graindays-tahoe"
release=https://github.com/benjym/yade-graindays/releases/download/workshop-1
export MACOSX_DEPLOYMENT_TARGET=26.0
mkdir -p "$build_root"/{src,dist}
cd "$build_root"

curl --fail --show-error --location --retry 3 --output runtime.tar.gz "$release/yade-workshop-1-runtime-arm64-tahoe.tar.gz"
printf '%s  %s\n' 8303e01836dff129105acc2b05afbd7e0c2feab5f56d4a8373513cefe730f695 runtime.tar.gz | shasum -a 256 -c -
tar -xzf runtime.tar.gz
patch -f grain-days-yade/lib/yade/py/yade/plot.py < "$repo_dir/macos-live-plot.patch"
curl --fail --show-error --location --retry 3 --output source.tar.gz "$release/yade-workshop-1-source.tar.gz"
printf '%s  %s\n' 3fc4c19d25f24c5f78131bfaade34b2cc8c495ec8d47a84d40707d5a2567b452 source.tar.gz | shasum -a 256 -c -
tar -xzf source.tar.gz --strip-components=1 -C src
tar -xzf src/pyqt6-6.12.1.tar.gz -C src

"$(brew --prefix python@3.15)/bin/python3.15" -m venv "$build_root/pyqt"
"$build_root/pyqt/bin/python" -m pip install --disable-pip-version-check --only-binary=:all: \
  PyQt6-sip==13.13.1 sip==6.17.3 PyQt-builder==1.21.0
bash "$repo_dir/scripts/build-pyqt.sh" "$build_root/src/pyqt6-6.12.1" "$build_root/pyqt"
packages="$build_root/pyqt/lib/python3.15/site-packages"
cp -R "$packages/PyQt6" "$packages"/pyqt6-*.dist-info grain-days-yade/libexec/python/
"$(brew --prefix python@3.15)/bin/python3.15" - "$repo_dir/scripts" <<'PY' | tee stage.log
from pathlib import Path
import sys
sys.path.insert(0, sys.argv[1])
stage = __import__('stage-runtime')
stage.relocate_vtk_and_viewer(Path('grain-days-yade').resolve(), Path('/opt/homebrew/opt/vtk'), None)
PY
bash "$repo_dir/scripts/bottle-runtime.sh" "$build_root" tahoe 26.0
