# GrainDays workshop validation

The release scope is examples 1–7 on Apple Silicon. The macOS 26.7.2 runner poured the Tahoe bottle through the public Brewfile and passed the Homebrew formula test. The corrected macOS 27 build also passed the workshop checks on macOS 27.2.1. The Cocoa checks opened a 3D view and advanced each simulation. Both slope examples also wrote VTK data in Cocoa.

The Tahoe checks included a rendered frame from the Cocoa viewer, a 10,000-step mechanics simulation, and VTK export and readback. Version `2026.1.0.2` also starts Example 1 in an interactive terminal, advances the simulation, and checks that the live plot refreshes with the new data. [View the Tahoe test run.](https://github.com/benjym/yade-graindays/actions/runs/47752858603)

| Example | Additional checks |
|---|---|
| 1. Bouncing ball | The headless run produced the contact-history data and plot. |
| 2. Drag force | The headless run wrote the drag histories and plot. |
| 3. Gravity deposition | The headless run wrote consolidation data and a plot. |
| 4. Parameter study | All 18 batch jobs completed. Post-processing produced both figures. |
| 5. Granular column | A 3,000-step run reached the cylinder lift and stop and wrote the final scene. |
| 6. Slope collapse | A 7,500-step run reached particle release, exported VTK, and wrote the final scene. |
| 7. Slope cycling | A 7,500-step run reached cycling, exported VTK, and wrote the final scene. |

The bounded runs for examples 5–7 verify the workshop events and outputs. The longer default headless runs exceeded the initial eight-minute test window.

## Example 8

The advanced slope simulations were exercised separately with bounded runs. The complex periodic variants loaded 110,251 spheres and ran ten steps. Both complex rigid-wall variants ran 1,000 steps. The four simple slope variants ran ten steps. The two simple periodic variants also completed their full runs and each wrote 64 VTK files. The remaining full advanced runs and the separate GrainLearning calibration workflow are outside this release’s validation.
