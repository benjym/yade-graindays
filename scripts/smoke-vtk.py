from pathlib import Path
from yade import config, utils

assert 'VTK' in config.features, config.features

prefix = Path('vtk-export-test')
prefix.mkdir(exist_ok=True)

sphere_a = utils.sphere((0, 0, 1), 0.125)
sphere_a.state.vel = (0, 1, 0)
sphere_b = utils.sphere((1, 0, 1), 0.25)
sphere_b.state.vel = (1, 0, -1)
O.bodies.append([
    sphere_a,
    sphere_b,
    utils.facet([(0, 0, 0), (2, 0, 0), (0, 2, 0)]),
])
O.engines = [
    VTKRecorder(
        fileName=str(prefix / 'demo-'),
        recorders=['spheres', 'facets', 'velocity'],
        iterPeriod=1,
    ),
]
O.step()
assert (prefix / 'demo-spheres.0.vtu').stat().st_size > 0
assert (prefix / 'demo-facets.0.vtu').stat().st_size > 0
print("YADE_VTK_WRITE_OK")
