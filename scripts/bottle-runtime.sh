#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_root="${1:?Provide the staged build directory}"
os="${2:?Pass the Homebrew macOS name}"
minimum="${3:?Pass the minimum macOS version}"
cd "$build_root"
mkdir -p dist
release=https://github.com/benjym/yade-graindays/releases/download/workshop-1
version=2026.1.0.2
runtime_asset="yade-workshop-1-runtime-$version-arm64-$os.tar.gz"
python_exec="$(brew --prefix python@3.15)/bin/python3.15"

COPYFILE_DISABLE=1 tar -czf "dist/$runtime_asset" grain-days-yade

dependencies=(python-tk@3.15 qtsvg)
while IFS= read -r dependency; do
  dependencies+=("$dependency")
done < <(sed -n "s/^Homebrew runtime formulas: //p" stage.log | tr "," "\n" | sed "s/^ //")
dependency_args=()
for dependency in "${dependencies[@]}"; do dependency_args+=(--dependency "$dependency"); done
mkdir -p local-tap/Formula
"$python_exec" "$repo_dir/scripts/write-formula.py" "dist/$runtime_asset" "file://$build_root/dist/$runtime_asset" \
  --version "$version" --macos "$os" --minimum-macos "$minimum" "${dependency_args[@]}" --output local-tap/Formula/yade.rb
git -C local-tap init -q -b main
git -C local-tap add Formula/yade.rb
git -C local-tap -c user.name=GrainDays -c user.email=graindays@users.noreply.github.com commit -qm 'Stage Tahoe bottle formula'
brew tap graindays-ci/bottle "file://$build_root/local-tap"
brew trust --formula graindays-ci/bottle/yade
brew install --build-bottle graindays-ci/bottle/yade
brew test graindays-ci/bottle/yade
"$python_exec" "$repo_dir/scripts/write-formula.py" "dist/$runtime_asset" "$release/$runtime_asset" \
  --version "$version" --macos "$os" --minimum-macos "$minimum" "${dependency_args[@]}" \
  --output "$(brew --prefix graindays-ci/bottle/yade)/.brew/yade.rb"
(
  cd dist
  brew bottle --json --no-rebuild --root-url="$release" graindays-ci/bottle/yade
)
