#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_root="${RUNNER_TEMP:?Set RUNNER_TEMP to a writable build directory}/graindays-tahoe"
release=https://github.com/benjym/yade-graindays/releases/download/workshop-1
source_asset=yade-workshop-1-source.tar.gz
export MACOSX_DEPLOYMENT_TARGET=26.0

mkdir -p "$build_root"/{dist,src}
cd "$build_root"
curl --fail --show-error --location --retry 3 --output "$source_asset" "$release/$source_asset"
printf '%s  %s\n' 3fc4c19d25f24c5f78131bfaade34b2cc8c495ec8d47a84d40707d5a2567b452 "$source_asset" | shasum -a 256 -c -
tar -xzf "$source_asset" --strip-components=1 -C src
tar -xzf src/pyqt6-6.12.1.tar.gz -C src

python_exec="$(brew --prefix python@3.15)/bin/python3.15"
"$python_exec" -m venv --system-site-packages "$build_root/python"
python_exec="$build_root/python/bin/python"
"$python_exec" -m pip install --disable-pip-version-check --only-binary=:all: \
  -r src/packaging/python-requirements.txt PyQt6-sip==13.13.1 sip==6.17.3 PyQt-builder==1.21.0

qt_prefix="$(brew --prefix qtbase)"
(
  cd src/pyqt6-6.12.1
  "$build_root/python/bin/sip-wheel" --confirm-license --qmake "$qt_prefix/bin/qmake" \
    --enable QtCore --enable QtGui --enable QtWidgets \
    --disabled-feature PyQt_Vulkan --disabled-feature PyQt_XCB --disabled-feature PyQt_Wayland \
    --no-designer-plugin --no-qml-plugin --no-dbus-python --jobs 2 --concatenate 24 \
    --qmake-setting 'QMAKE_APPLE_DEVICE_ARCHS = arm64' \
    --qmake-setting 'QMAKE_MACOSX_DEPLOYMENT_TARGET = 26.0' \
    --qmake-setting 'QMAKE_CXXFLAGS_RELEASE = -O1'
  "$python_exec" -m pip install --no-deps ./*.whl
)
"$python_exec" -c 'from PyQt6.QtCore import qVersion; from PyQt6 import QtGui, QtWidgets; print("Qt", qVersion())'

cmake -S src/libQGLViewer -B qgl-build -G Ninja \
  -DCMAKE_PREFIX_PATH="$qt_prefix" -DCMAKE_INSTALL_PREFIX="$build_root/qgl" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_CXX_FLAGS=-DGL_SILENCE_DEPRECATION
cmake --build qgl-build --parallel 2 --target QGLViewer
cmake --install qgl-build

bash "$repo_dir/scripts/configure-yade.sh" "$build_root/src/yade" "$build_root/yade-build" \
  "$build_root/yade-install" "$build_root/python" "$build_root/qgl"
cmake --build yade-build --parallel 2
cmake --install yade-build

stage="$build_root/grain-days-yade"
"$python_exec" "$repo_dir/scripts/stage-runtime.py" --yade-prefix "$build_root/yade-install" \
  --qglviewer "$build_root/qgl/lib/libQGLViewer.dylib" \
  --site-packages "$build_root/python/lib/python3.15/site-packages" --output "$stage" | tee stage.log

license_dir="$stage/share/licenses/graindays-yade"
mkdir -p "$license_dir"
cp src/yade/LICENSE "$license_dir/YADE.txt"
cp "$(brew --prefix vtk)/Copyright.txt" "$license_dir/VTK.txt"
cp src/pyqt6-6.12.1/LICENSE "$license_dir/PyQt6-LICENSE"
cp "$repo_dir/BUILD.md" "$license_dir/source.md"
bash "$repo_dir/scripts/bottle-tahoe-runtime.sh" "$build_root"
