#!/usr/bin/env python3
"""Generate the tap formula from a verified runtime bundle."""

import argparse
import hashlib
from pathlib import Path


parser = argparse.ArgumentParser()
parser.add_argument('asset', type=Path)
parser.add_argument('url')
parser.add_argument('--version', required=True)
parser.add_argument('--macos', default='golden_gate')
parser.add_argument('--minimum-macos', default='27.2')
parser.add_argument('--dependency', action='append', required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()
with args.asset.open('rb') as stream:
    sha = hashlib.file_digest(stream, 'sha256').hexdigest()

dependencies = '\n'.join(f'  depends_on "{name}"' for name in sorted(set(args.dependency)))
args.output.write_text(f'''class Yade < Formula
  desc "YADE discrete element simulator for the GrainDays workshop"
  homepage "https://yade-dem.org/"
  url "{args.url}"
  version "{args.version}"
  sha256 "{sha}"
  license all_of: ["GPL-2.0-or-later", "GPL-3.0-only", "BSD-3-Clause"]

  depends_on arch: :arm64
  depends_on macos: :{args.macos}
{dependencies}

  pour_bottle? do
    reason "The workshop runtime requires macOS {args.minimum_macos} or later."
    satisfy {{ MacOS.full_version >= "{args.minimum_macos}" }}
  end

  def install
    odie "The workshop runtime requires macOS {args.minimum_macos} or later." if MacOS.full_version < "{args.minimum_macos}"
    prefix.install "bin", "lib", "libexec", "share"
  end

  test do
    (testpath/"workshop-smoke.py").write <<~PYTHON
      from pathlib import Path
      from yade import config, utils
      assert {{"QT6", "VTK"}}.issubset(config.features), config.features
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
      output = shell_output("#{{bin}}/yade -n -x workshop-smoke.py 2>&1")
      assert_match expected, output
    end
  end
end
''')
