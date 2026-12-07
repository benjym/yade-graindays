class Yade < Formula
  desc "YADE discrete element simulator for the GrainDays workshop"
  homepage "https://yade-dem.org/"
  url "https://github.com/benjym/yade-graindays/releases/download/workshop-1/yade-workshop-1-runtime-arm64.tar.gz"
  version "2026.1.0.1"
  sha256 "b5b16c6e57934a2f1bb82d7325dc98596fad7c6b2e3caada93b8075e168939de"
  license all_of: ["GPL-2.0-or-later", "GPL-3.0-only", "BSD-3-Clause"]

  on_tahoe do
    url "https://github.com/benjym/yade-graindays/releases/download/workshop-1/yade-workshop-1-runtime-arm64-tahoe.tar.gz"
    sha256 "8303e01836dff129105acc2b05afbd7e0c2feab5f56d4a8373513cefe730f695"
  end

  bottle do
    root_url "https://github.com/benjym/yade-graindays/releases/download/workshop-1"
    sha256 cellar: :any, arm64_golden_gate: "ca5ad64bcbe8c0c658e16a9692254bba86b4e3f831b0f2d22c345b6bd8f3ce61"
    sha256 cellar: :any, arm64_tahoe: "31b87ecc539bd0a62bef5c9be8a0e6e616e2ceaff2d68d449d6a5e9b8599c10d"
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
      from yade import config, utils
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
