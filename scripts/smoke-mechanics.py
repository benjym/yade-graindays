from yade import utils

floor = O.bodies.append(utils.box((0, 0, -0.05), (0.5, 0.5, 0.05), fixed=True))
ball = O.bodies.append(utils.sphere((0, 0, 0.2), 0.1))

O.engines = [
    ForceResetter(),
    InsertionSortCollider([Bo1_Box_Aabb(), Bo1_Sphere_Aabb()]),
    InteractionLoop(
        [Ig2_Box_Sphere_ScGeom()],
        [Ip2_FrictMat_FrictMat_FrictPhys()],
        [Law2_ScGeom_FrictPhys_CundallStrack()],
    ),
    NewtonIntegrator(gravity=(0, 0, -9.81), damping=0.5),
]
O.dt = 0.2 * utils.PWaveTimeStep()
O.run(10000, True)

assert O.iter == 10000, O.iter
assert O.interactions[floor, ball].isReal, "The ball never settled into contact"
height = O.bodies[ball].state.pos[2]
assert 0.09 < height < 0.11, height
print(f"YADE_SMOKE_OK steps={O.iter} sphere_height={height:.6f}")
