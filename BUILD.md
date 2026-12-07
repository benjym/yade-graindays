# Building the GrainDays runtime

The runtime uses the following source revisions and tools:

- [YADE](https://gitlab.com/yade-dev/trunk), commit `c184484`, plus the patch in this repository.
- [libQGLViewer 2.9.1](https://github.com/GillesDebunne/libQGLViewer/tree/v2.9.1), built against Homebrew Qt Base.
- [PyQt6 6.12.1](https://pypi.org/project/PyQt6/6.12.1/), built from the GPL source archive against Homebrew Qt Base and Qt SVG. The wheel contains QtCore, QtGui, QtWidgets, and QtSvg. IPython uses QtSvg when it starts YADE’s interactive Qt session. The source archive SHA-256 is `17bb18b3ae953ab54b23026291ecea2579b028597b56c281a752c8ed66dd1a58`.
- [VTK 9.7.2](https://gitlab.kitware.com/vtk/vtk/-/tree/v9.7.2), using the arm64 Homebrew bottle. The package stages only the native libraries in YADE’s dependency graph.
- Homebrew Python 3.15, Boost, Boost.Python and Eigen 3. Python runtime package versions are included in the payload metadata.

Use the release’s source archive for the exact sources and build files. The corresponding upstream source links and dependency notices are included with the runtime.

Build libQGLViewer with CMake and Ninja using a private install prefix. Use the Homebrew Qt Base `qmake` to build the three PyQt modules:

```sh
sip-wheel --confirm-license \
  --qmake "$(brew --prefix qtbase)/bin/qmake" \
  --enable QtCore --enable QtGui --enable QtWidgets --enable QtSvg \
  --disabled-feature PyQt_Vulkan --disabled-feature PyQt_XCB \
  --disabled-feature PyQt_Wayland --no-designer-plugin --no-qml-plugin \
  --no-dbus-python --qmake-setting 'QMAKE_APPLE_DEVICE_ARCHS = arm64'
```

Configure YADE with CMake, Ninja, `DISABLE_ALL=ON`, `ENABLE_GUI=ON`, `USE_QT6=ON`, `ENABLE_VTK=ON`, and `NOSUFFIX=ON`. See the release source archive for the exact build configuration. Install to a staging prefix, then run `scripts/stage-runtime.py --help` to package the tested installation with its Python modules and VTK libraries.

The [Tahoe build workflow](.github/workflows/tahoe-bottle.yml) builds on Apple Silicon with a macOS 26.0 deployment target. The [workshop verification workflow](.github/workflows/tahoe-workshop.yml) pours the uploaded bottle through the public Brewfile on a fresh Tahoe runner and runs the workshop examples.

Apply [the macOS live plot patch](macos-live-plot.patch) to the YADE source archive before packaging version `2026.1.0.2`. The patch schedules Qt redraws on the main event loop.

Run `brew test benjym/graindays/yade` after installing a new bottle. Before publishing, also run the Cocoa viewer and GrainDays examples against the packaged launcher.
