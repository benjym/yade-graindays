#!/bin/bash
set -euo pipefail

source_dir="${1:?Pass the PyQt source directory}"
python_env="${2:?Pass the Python build environment}"
qt_prefix="$(brew --prefix qtbase)"
cd "$source_dir"
"$python_env/bin/sip-wheel" --confirm-license --qmake "$qt_prefix/bin/qmake" \
  --enable QtCore --enable QtGui --enable QtWidgets --enable QtSvg \
  --disabled-feature PyQt_Vulkan --disabled-feature PyQt_XCB --disabled-feature PyQt_Wayland \
  --no-designer-plugin --no-qml-plugin --no-dbus-python --jobs 2 --concatenate 24 \
  --qmake-setting 'QMAKE_APPLE_DEVICE_ARCHS = arm64' \
  --qmake-setting "QMAKE_MACOSX_DEPLOYMENT_TARGET = ${MACOSX_DEPLOYMENT_TARGET:?}" \
  --qmake-setting 'QMAKE_CXXFLAGS_RELEASE = -O1'
"$python_env/bin/python" -m pip install --no-deps ./*.whl
"$python_env/bin/python" -c 'from PyQt6.QtCore import qVersion; from PyQt6 import QtGui, QtSvg, QtWidgets; print("Qt", qVersion())'
