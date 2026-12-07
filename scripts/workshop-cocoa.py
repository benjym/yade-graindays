from pathlib import Path
import sys
import time

from PyQt6.QtWidgets import QApplication
from yade import qt

application = QApplication.instance()
assert application.platformName() == 'cocoa', application.platformName()
source = Path(sys.argv[1])
exec(compile(source.read_bytes(), str(source), 'exec'))
assert O.bodies, 'The example did not create any bodies'
assert qt.views(), 'The example did not open a 3D viewer'
for _ in range(8):
    application.processEvents()
    time.sleep(0.04)
if source.name.startswith(('example06', 'example07')):
    vtk.dead = False
O.run(3, True)
if source.name.startswith(('example06', 'example07')):
    mesh_files = list(Path('paraview').glob('*.vtu'))
    assert mesh_files, 'The VTK engine did not write a mesh'
print(f'GRAINDAYS_COCOA_OK example={source.name} iter={O.iter} views={len(qt.views())}', flush=True)
for widget in application.topLevelWidgets():
    widget.close()
application.processEvents()
