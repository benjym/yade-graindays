class Yade < Formula
  desc "YADE discrete element simulator for the GrainDays workshop"
  homepage "https://yade-dem.org/"
  url "https://github.com/benjym/yade-graindays/releases/download/workshop-1/yade-workshop-1-runtime-2026.1.0.2-arm64-golden_gate.tar.gz"
  version "2026.1.0.2"
  sha256 "72d4ad9f01a53b2b025e1b46543de03e67b83f2e7fd6e5324fbf17ccf05be6ae"
  license all_of: ["GPL-2.0-or-later", "GPL-3.0-only", "BSD-3-Clause"]

  on_tahoe do
    url "https://github.com/benjym/yade-graindays/releases/download/workshop-1/yade-workshop-1-runtime-2026.1.0.2-arm64-tahoe.tar.gz"
    sha256 "7db562bf2f4f04199647bbf770316bce96ffa6a216289b7b8e93baa23a7b2a15"
  end

  bottle do
    root_url "https://github.com/benjym/yade-graindays/releases/download/workshop-1"
    sha256 cellar: :any, arm64_golden_gate: "be4fc116f8c12a8919526684ec8503c4fb8cb01f01d8839c10c2f3091d34b2d6"
    sha256 cellar: :any, arm64_tahoe: "b18894eab78018c9df4d2208baef2d9ece8e8c49f765842d564d815004da3265"
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on "boost"
  depends_on "boost-python3"
  depends_on "fmt"
  depends_on "jpeg-turbo"
  depends_on "jsoncpp"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "lz4"
  depends_on "pugixml"
  depends_on "python-tk@3.15"
  depends_on "python@3.15"
  depends_on "qtbase"
  depends_on "qtsvg"
  depends_on "scnlib"
  depends_on "verdict"
  depends_on "xz"

  pour_bottle? do
    reason "The workshop runtime requires macOS Tahoe or macOS 27.2 and later."
    satisfy { MacOS.version == :tahoe || MacOS.full_version >= "27.2" }
  end

  def install
    unless MacOS.version == :tahoe || MacOS.full_version >= "27.2"
      odie "The workshop runtime requires macOS Tahoe or macOS 27.2 and later."
    end
    prefix.install "bin", "lib", "libexec", "share"
  end

  test do
    (testpath/"workshop-smoke.py").write <<~PYTHON
      from pathlib import Path
      from PyQt6 import QtSvg
      from yade import config, utils
      assert QtSvg.QSvgRenderer
      assert {"QT6", "VTK"}.issubset(config.features), config.features
      O.bodies.append(utils.sphere((0, 0, 0), 0.125))
      O.engines = [VTKRecorder(fileName="smoke-", recorders=["spheres"], iterPeriod=1)]
      O.step()
      assert Path("smoke-spheres.0.vtu").stat().st_size > 0
      print("GrainDays YADE smoke test passed")
    PYTHON
    with_env(
      YADE_NO_REMOTE: "1",
      XDG_CONFIG_HOME: testpath/"config",
      IPYTHONDIR: testpath/"ipython",
      MPLCONFIGDIR: testpath/"matplotlib",
    ) do
      expected = "GrainDays YADE smoke test passed"
      output = shell_output("#{bin}/yade -n -x workshop-smoke.py 2>&1")
      assert_match expected, output
    end
  end
end
