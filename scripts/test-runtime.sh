#!/bin/bash
set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
yade="$(brew --prefix)/opt/yade/bin/yade"
"$yade" -n -x "$scripts/smoke-vtk.py" | tee vtk.log
"$(brew --prefix vtk)/bin/vtkpython" "$scripts/read-vtk.py" | tee -a vtk.log
"$yade" -n -x "$scripts/smoke-mechanics.py" | tee mechanics.log
QT_QPA_PLATFORM=cocoa "$yade" -x "$scripts/smoke-cocoa.py" 2>&1 | tee cocoa.log
grep -q 'YADE_COCOA_OK' cocoa.log
grep -q 'YADE_VTK_READ_OK' vtk.log
grep -q 'YADE_SMOKE_OK steps=10000' mechanics.log
