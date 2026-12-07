#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_root="${RUNNER_TEMP:?}/graindays-tahoe"
mkdir -p "$build_root"
cd "$build_root"
seed=yade-workshop-1-runtime-arm64-tahoe.tar.gz
curl --fail --show-error --location --retry 3 --output "$seed" \
  "https://github.com/benjym/yade-graindays/releases/download/workshop-1/$seed"
printf '%s  %s\n' 1b4ee094a74a92d50196f8998ee28be3fb9cb073afbc5bfdcb09ad130e556267 "$seed" | shasum -a 256 -c -
tar -xzf "$seed"
"$(brew --prefix python@3.15)/bin/python3.15" - "$repo_dir/scripts" <<'PYTHON' | tee stage.log
from pathlib import Path
import sys
sys.path.insert(0, sys.argv[1])
stage = __import__('stage-runtime')
stage.relocate_vtk_and_viewer(Path('grain-days-yade').resolve(), Path('/opt/homebrew/opt/vtk'), None)
PYTHON
bash "$repo_dir/scripts/bottle-tahoe-runtime.sh" "$build_root"
