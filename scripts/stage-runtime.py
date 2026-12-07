#!/usr/bin/env python3
"""Stage a relocatable Apple Silicon YADE workshop runtime."""

import argparse
from pathlib import Path
import os
import re
import shutil
import subprocess


def checked(command):
    return subprocess.check_output([str(value) for value in command], text=True)


def dependencies(binary):
    for line in checked(('otool', '-arch', 'arm64', '-L', binary)).splitlines()[1:]:
        if line.startswith('\t'):
            yield line.strip().partition(' (compatibility version')[0]


def mach_o_files(root):
    magics = {b'\xcf\xfa\xed\xfe', b'\xfe\xed\xfa\xcf', b'\xca\xfe\xba\xbe', b'\xca\xfe\xba\xbf'}
    for file in root.rglob('*'):
        if file.is_symlink() or not file.is_file():
            continue
        if file.suffix not in {'.so', '.dylib'}:
            continue
        with file.open('rb') as stream:
            if stream.read(4) in magics:
                yield file


def copy_python_packages(source, dest):
    excluded = {'pip', 'setuptools', '_distutils_hack', 'wheel', '__pycache__'}
    for child in source.iterdir():
        if child.name in excluded or child.suffix == '.pth':
            continue
        if child.name.startswith(('pip-', 'setuptools-', 'wheel-')):
            continue
        target = dest / child.name
        if child.is_dir():
            shutil.copytree(child, target, dirs_exist_ok=True, ignore=shutil.ignore_patterns('__pycache__'))
        else:
            shutil.copy2(child, target)


def write_launcher(prefix, local_prefix, name):
    script = prefix / 'bin' / name
    entry = prefix / 'libexec' / f'{name}-entry.py'
    text = script.read_text().split('\n', 1)[1]
    old_path = repr(str(local_prefix / 'lib/yade/py'))
    text, changed = re.subn(
        rf'sys\.path\.insert\((\d),{re.escape(old_path)}\)',
        r"sys.path.insert(\1, os.path.join(os.environ['YADE_PREFIX'], 'lib/yade/py'))",
        text,
    )
    if changed != 1:
        raise ValueError(f'{name}: expected one Python module path')
    text = text.replace(f"{str(local_prefix)!r} if 'YADE_PREFIX' not in os.environ else os.environ['YADE_PREFIX']",
                        "os.environ['YADE_PREFIX']")
    if name == 'yade':
        text = text.replace(
            'if __name__ == "__main__" and not opts.mpi_mode:',
            'if __name__ == "__main__" and not opts.mpi_mode and not os.getenv("YADE_NO_REMOTE"):',
        )
    if name == 'yade-batch':
        text = text.replace("server=HTTPServer(('',port),HttpStatsServer)", "server=HTTPServer(('127.0.0.1',port),HttpStatsServer)")
        text = text.replace("nCpu=1\n\ttry:", "nCpu=os.cpu_count() or 1\n\ttry:")
        text = re.sub(r"\n\t\tprint\('WARNING: No cpuinfo available![^\n]+", "", text)
    entry.write_text(text)
    script.write_text(f'''#!/bin/sh
set -eu
python=/opt/homebrew/opt/python@3.15/bin/python3.15
prefix="$("$python" -I -S -c 'import pathlib, sys; print(pathlib.Path(sys.argv[1]).resolve().parents[1])' "$0")"
export YADE_PREFIX="$prefix"
export PYTHONPATH="$prefix/libexec/python"
export QT_API=pyqt6
export MPLBACKEND="${{MPLBACKEND:-QtAgg}}"
exec "$python" -s "$prefix/libexec/{entry.name}" "$@"
''')
    script.chmod(0o755)


def relocate_vtk_and_viewer(prefix, vtk_prefix, viewer):
    private_libs = prefix / 'libexec' / 'native'
    private_libs.mkdir(exist_ok=True)
    native_bins = tuple(mach_o_files(prefix / 'lib'))
    copied = {}
    if viewer:
        target = private_libs / viewer.name
        shutil.copy2(viewer, target)
        copied['@rpath/' + viewer.name] = target
        copied[str(viewer)] = target

    def vtk_library(reference):
        reference_path = Path(reference)
        return reference_path.name.startswith('libvtk') and (
            reference.startswith('@rpath/') or (reference_path.is_absolute() and '/vtk/' in reference)
        )

    pending = [*native_bins, *sorted(mach_o_files(private_libs))]
    scanned = set()
    while pending:
        binary = pending.pop()
        if binary in scanned:
            continue
        scanned.add(binary)
        for reference in dependencies(binary):
            if reference in copied or not vtk_library(reference):
                continue
            source = vtk_prefix / 'lib' / Path(reference).name
            target = private_libs / source.name
            if not target.exists():
                shutil.copy2(source, target)
            copied[reference] = target
            pending.append(target)

    staged_paths = set(mach_o_files(private_libs))
    for file in (*native_bins, *sorted(staged_paths)):
        refs = tuple(dependencies(file))
        flags = []
        for ref in refs:
            if ref not in copied or (file in staged_paths and file.name == Path(ref).name):
                continue
            relative = os.path.relpath(copied[ref], file.parent)
            flags.extend(('-change', ref, f'@loader_path/{relative}'))
        if file in staged_paths:
            flags.extend(('-id', f'@rpath/{file.name}'))
        load_commands = checked(('otool', '-l', file))
        for match in re.findall(r'^\s+path (/Users/[^\n]+?) \(offset', load_commands, re.MULTILINE):
            flags.extend(('-delete_rpath', match))
        if flags:
            checked(('install_name_tool', *flags, file))
            checked(('codesign', '--force', '--sign', '-', file))

    formulas = set()
    for file in mach_o_files(prefix):
        for ref in dependencies(file):
            if vtk_library(ref) and not (file.parent == private_libs and ref == f'@rpath/{file.name}'):
                raise ValueError(f'Unresolved VTK dependency {ref} in {file}')
            if ref.startswith(('/Users/', '/private/tmp/', '/opt/homebrew/opt/vtk/')):
                raise ValueError(f'Unexpected local runtime dependency {ref} in {file}')
            if ref.startswith('/opt/homebrew/opt/'):
                formulas.add(Path(ref).parts[4])
    print('Homebrew runtime formulas:', ', '.join(sorted(formulas)))
    print(f'Packaged {len(staged_paths)} native libraries')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--yade-prefix', type=Path, required=True)
    parser.add_argument('--vtk-prefix', type=Path, default=Path('/opt/homebrew/opt/vtk'))
    parser.add_argument('--qglviewer', type=Path)
    parser.add_argument('--site-packages', type=Path, action='append', required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    prefix = args.output.resolve()
    local_prefix = args.yade_prefix.resolve()
    shutil.copytree(local_prefix, prefix, ignore=shutil.ignore_patterns('__pycache__'))
    python_dir = prefix / 'libexec' / 'python'
    python_dir.mkdir(parents=True)
    for source in args.site_packages:
        copy_python_packages(source, python_dir)
    for name in ('yade', 'yade-batch'):
        write_launcher(prefix, local_prefix, name)
    symlink = prefix / 'bin' / 'yade.py'
    if not symlink.exists():
        symlink.symlink_to('yade')
    config = prefix / 'lib/yade/py/yade/config.py'
    text = config.read_text()
    text = re.sub(r"(?m)^sourceRoot=.*$", "sourceRoot=prefix", text)
    text = text.replace(f"{str(local_prefix)!r} if 'YADE_PREFIX' not in os.environ else os.environ['YADE_PREFIX']",
                        "os.environ['YADE_PREFIX']")
    config.write_text(text)
    relocate_vtk_and_viewer(prefix, args.vtk_prefix, args.qglviewer)


if __name__ == '__main__':
    main()
