from pathlib import Path
import time

from PIL import Image
from PyQt6.QtWidgets import QApplication
from yade import config, qt, utils

application = QApplication.instance()
assert application is not None
assert application.platformName() == 'cocoa', application.platformName()
assert 'QT6' in config.features, config.features

O.bodies.append(utils.sphere((0, 0, 0), 0.5, color=(1, 0, 0), fixed=True))
qt.Controller()
viewer = qt.View(timeout=10)
viewer.axes = False
viewer.fitSphere((0, 0, 0), 1.2)
screenshot = Path('yade-cocoa-sphere.png').resolve()
viewer.saveSnapshot(str(screenshot))

deadline = time.monotonic() + 12
while not screenshot.is_file() and time.monotonic() < deadline:
    application.processEvents()
    time.sleep(0.05)
assert screenshot.is_file(), 'The viewer did not save a frame'
with Image.open(screenshot) as image:
    rgb = image.convert('RGB')
    red_pixels = sum(r > 80 and r > 2 * g and r > 2 * b for r, g, b in rgb.getdata())
    assert red_pixels >= 100, f'Only {red_pixels} red pixels'
    print(f'YADE_COCOA_OK platform={application.platformName()} frame={rgb.size} red_pixels={red_pixels}', flush=True)
viewer.close()
for widget in application.topLevelWidgets():
    widget.close()
application.processEvents()
