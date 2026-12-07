#!/bin/bash
set -euo pipefail

if [[ $# != 5 ]]; then
    printf 'Usage: %s SOURCE BUILD INSTALL PYTHON_ENV QGLVIEWER_PREFIX\n' "$0" >&2
    exit 2
fi
source_dir=$1
build_dir=$2
install_dir=$3
python_env=$4
qglviewer=$5
brew_prefix="$(brew --prefix)"
qt_prefix="$(brew --prefix qtbase)"
boost_prefix="$(brew --prefix boost)"
eigen_prefix="$(brew --prefix eigen@3)"
vtk_prefix="$(brew --prefix vtk)"

boost_python_config=
for config in "$brew_prefix"/lib/cmake/boost_python-*; do
    if [[ -d "$config" ]]; then
        boost_python_config=$config
        break
    fi
done
if [[ -z "$boost_python_config" ]]; then
    printf 'Boost.Python CMake configuration was not found\n' >&2
    exit 1
fi

cmake -S "$source_dir" -B "$build_dir" -G Ninja \
    -DCMAKE_INSTALL_PREFIX="$install_dir" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_FLAGS_RELEASE="-O1 -DNDEBUG" \
    -DCMAKE_CXX_FLAGS="-DGL_SILENCE_DEPRECATION" \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    "-DCMAKE_PREFIX_PATH=$eigen_prefix;$boost_prefix;$qt_prefix;$qglviewer;$vtk_prefix" \
    "-DPYTHON_EXECUTABLE=$python_env/bin/python" \
    -DBoost_PYTHON_VERSION=3.15 \
    "-Dboost_python_DIR=$boost_python_config" \
    "-DQGLVIEWER_INCLUDE_DIR=$qglviewer/include" \
    "-DQGLVIEWER_LIBRARIES=$qglviewer/lib/libQGLViewer.dylib" \
    "-DYADE_PYUIC_EXECUTABLE=$python_env/bin/pyuic6" \
    "-DYADE_RCC_EXECUTABLE=$qt_prefix/share/qt/libexec/rcc" \
    -DDISABLE_ALL=ON -DENABLE_GUI=ON -DUSE_QT6=ON -DENABLE_VTK=ON \
    -DDISABLE_SAVE_TEMPS=ON -DNOSUFFIX=ON \
    -DYADE_VERSION=2026.1.0-qt-c184484
