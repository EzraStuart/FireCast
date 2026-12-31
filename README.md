# FireCast

A wildfire spread simulator I'm building in my spare time. The fire front burns outwards through fuel and gets pushed along by the wind. For now it's all in MATLAB, using a level-set method to track the front.

## MatlabFireProject

### Usage
```matlab
runMatlabFireProject
```
Run this from the repo root in the MATLAB command window to start the GUI.

### Model
The front is the zero level set of $\varphi(\mathbf{x}, t)$, with $\varphi < 0$ inside the burnt region. With fuel spread rate $F$ and wind $\mathbf{w}$, $\varphi$ evolves by

$$\varphi_t + F\,|\nabla\varphi| + \max(\mathbf{w}\cdot\nabla\varphi,\ 0) = 0.$$

The max enforces the entropy condition that burnt ground cannot be 'unburnt'.

### Methods
I started with marker tracking (`MarkerFire`), moving points on the front along the normal. It blew up whenever markers got pushed together on a non-convex part of the front, because the denominator of the unit normal goes to zero. That led me to Sethian's level-set approach (`LevelSetFire`), which also copes with fronts merging. It uses the Osher–Sethian upwind scheme for $F|\nabla\varphi|$, upwinding for the wind term and forward Euler in time.

There's also a central-difference option (`enumSpatialScheme.centralDifferences`). Von Neumann analysis shows it's unconditionally unstable with forward Euler. Upwind is only conditionally stable, so `dt` has to satisfy a CFL condition.

### Verification
`ConvergenceTest.runCircleTest` checks against a case with an exact answer: a circle with no wind. A spark of radius 0.5 with $F = 1$ should be a circle of radius 1.5 at $t = 1$, so $\varphi = |\mathbf{x}| - 1.5$. The test halves `dx` from 0.05 down to 0.00625 (with `dt = 0.45 dx`). It measures the mean and max error within 0.15 of the front, and prints the observed order between grids.

### In progress
- Simplified Fendell–Wolff wind model (as described by Fendell et al 2007)

### Layout
- `msrc/`: solver classes (`Fire`, `LevelSetFire`, `MarkerFire`), environment and initial conditions, the GUI and the convergence test
- `msrc/enums/`: options (fire type, scheme, spread model, front shape)
- `data/`: ERA5 download script and exploration notebook

### References
Sethian, *Theory, Algorithms, and Applications of Level Set Methods for Propagating Interfaces*, 1995.
Rehm & McDermott, *Fire-Front Propagation Using the Level Set Method*, 2009
Mallet, Keyes & Fendell, *Modelling Wildland Fire Propagation with Level Set Methods*, 2007