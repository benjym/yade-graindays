from math import isclose
from vtkmodules.vtkIOXML import vtkXMLUnstructuredGridReader

def read_export(name):
    reader = vtkXMLUnstructuredGridReader()
    path = f'vtk-export-test/demo-{name}.0.vtu'
    assert reader.CanReadFile(path), path
    reader.SetFileName(path)
    reader.Update()
    assert reader.GetErrorCode() == 0, reader.GetErrorCode()
    return reader.GetOutput()

spheres = read_export('spheres')
assert spheres.GetNumberOfPoints() == 2
assert spheres.GetPoint(0) == (0, 0, 1)
assert spheres.GetPoint(1) == (1, 0, 1)
radii = spheres.GetPointData().GetArray('radii')
velocities = spheres.GetPointData().GetArray('linVelVec')
assert isclose(radii.GetTuple1(0), 0.125)
assert isclose(radii.GetTuple1(1), 0.25)
assert velocities.GetTuple3(0) == (0, 1, 0)
assert velocities.GetTuple3(1) == (1, 0, -1)

facets = read_export('facets')
assert facets.GetNumberOfPoints() == 3
assert facets.GetNumberOfCells() == 1
print("YADE_VTK_READ_OK spheres=2 facets=1 radii=0.125,0.25 velocity=verified")
