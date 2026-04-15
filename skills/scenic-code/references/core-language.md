# Core Language

## Contents

1. Core concepts
2. Installation and running
3. Primitive types
4. Imports, models, and parameters
5. Object model and classes
6. Object creation and specifiers
7. Distributions
8. Operators and expressions
9. Regions and workspace
10. Requirements
11. Loops and control-flow restrictions
12. Important gotchas

## 1. Core Concepts

- A scene is a configuration of objects with concrete sampled properties.
- A scenario is a distribution over scenes, optionally with dynamic behaviors.
- Scenic is built on Python, but adds syntax for geometry, distributions,
  constraints, and temporal behavior.
- The ego object is special and acts as the default reference for many
  operators and visibility rules.

## 2. Installation and Running

Typical local use:

```bash
pip install scenic
scenic myScenario.scenic
scenic myScenario.scenic --simulate
scenic myScenario.scenic --2d
```

When writing code for a repo, prefer the repo's own run commands and examples
over assuming global CLI defaults.

## 3. Primitive Types

| Type | Notes |
|------|-------|
| `bool` | Standard Python truth values |
| `float` / scalar | Distances, angles, weights, etc. |
| `Vector` | 3D vector |
| heading | Yaw-like angle in the XY plane |
| `Orientation` | Full 3D orientation |
| `VectorField` | Maps points to orientations |
| `Region` | Set of points in space |
| `Shape` | Geometric shape for an object |

### Vectors

```scenic
pos = (1, 2, 3)
origin2d = 0 @ 0
pos2d = 1 @ 2   # local 2D shorthand in contexts that support it
```

Tuple and `@` forms are the most common in Scenic examples. Use explicit vector
constructor forms only when the surrounding codebase already does.

### Headings and Orientation

- Scenic headings are measured counterclockwise from North, i.e. the positive Y
  axis in Scenic's default frame.
- `heading = 0` means facing positive Y.
- Full 3D orientation is represented through `parentOrientation`, `yaw`,
  `pitch`, and `roll`.

## 4. Imports, Models, and Parameters

### Models

Use a `model ...` statement when you need a specific world model:

```scenic
model scenic.domains.driving.model
```

Do not invent a model path. Read local examples or model files first.

### Imports

Scenic supports imports of Scenic and Python modules:

```scenic
import myModule
from scenic.simulators.gta.model import Car
```

### Parameters

Use `param` to expose configuration:

```scenic
param map = localPath("Town01.xodr")
param weather = "SUNNY"
param nObstacles = 3
```

Read via `globalParameters` when needed:

```scenic
count = globalParameters.nObstacles
```

### Top-Level Python

Top-level constants, helper functions, dictionaries, and deterministic loops
are fine. Keep top-level control flow deterministic.

## 5. Object Model and Classes

Built-in hierarchy:

```text
Point -> OrientedPoint -> Object
```

### Important Built-in Properties

From `Point`:

- `position`
- `visibleDistance`
- `viewRayDensity`
- `mutationScale`

From `OrientedPoint`:

- `orientation`
- `parentOrientation`
- `yaw`
- `pitch`
- `roll`
- `heading`
- `viewAngles`

From `Object`:

- `width`
- `length`
- `height`
- `shape`
- `color`
- `allowCollisions`
- `regionContainedIn`
- `requireVisible`
- `behavior`
- `velocity`
- `speed`
- `angularVelocity`
- `angularSpeed`

### Defining Classes

Scenic classes can define properties, attributes, and methods like Python
classes, but most Scenic scenario code uses them mainly to package property
defaults and reusable helper logic.

```scenic
class Item(Object):
    label: ""
    variant: ""
    width: 0.5
    length: 0.5
    height: 0.5
```

Canonical Scenic examples mostly use classes for default properties. Prefer
that style unless a local repo already relies on class methods.

Default values can depend on other properties via `self`, but keep the
dependency graph coherent.

### Shape Reminder

Common shapes include:

- `BoxShape`
- `SpheroidShape`
- `CylinderShape`
- `ConeShape`
- `MeshShape`

For mesh-backed objects, prefer the repo's existing world model definitions
instead of re-specifying dimensions and mesh metadata everywhere.

## 6. Object Creation and Specifiers

### Basic Syntax

```scenic
obj = new ClassName [specifier, specifier, ...]
```

In Scenic 3, `new` is required.

### General `with` Specifier

```scenic
obj = new Object with width 2, with color (1, 0, 0)
```

`with ...` is explicit and high-priority.

### Position Specifiers

```scenic
new Object at (1, 2, 0)
new Object in myRegion
new Object contained in myRegion
new Object on ground
new Object on table
new Object left of ego by 2
new Object ahead of car by 10
new Object offset by Vector(1, 2, 0)
new Object offset along roadDirection by Vector(0, 10, 0)
new Object beyond taxi by 5 from observer
new Object following roadDirection from ego for 30
new Object visible
new Object not visible from observer
```

Important distinction:

- `in region`: samples the position in the region.
- `contained in region`: requires the whole bounding box to fit inside.

### Orientation Specifiers

```scenic
new Object facing 90 deg
new Object facing (45 deg, 0, 0)
new Object facing roadDirection
new Object facing toward ego
new Object facing directly toward target
new Object apparently facing 90 deg
```

Relative and surface-based specifiers often also set `parentOrientation`
optionally.

### Specifier Priorities

Different specifiers write properties at different priorities. Explicit `with`
specifiers have high priority; some other specifiers provide defaults that can
be overridden.

Do not reduce this to a blanket "specifier order does not matter." The final
result is determined by specifier priorities, dependencies, and modifying
specifiers such as `on region`, not by a simple left-to-right rule.

### Readable Placement Pattern

```scenic
anchor = new OrientedPoint on curb
parked = new Car left of anchor by 0.25, facing anchor
```

Use `OrientedPoint` anchors when relative placement would otherwise become hard
to read.

## 7. Distributions

### Common Built-ins

```scenic
x = Range(0, 10)
n = DiscreteRange(1, 5)
speed = Normal(60, 10)
speed = TruncatedNormal(60, 10, 40, 80)
color = Uniform("red", "blue", "green")
weather = Discrete({"sunny": 3, "cloudy": 2, "rainy": 1})
```

Distributions are sampled when the scene is generated, not when they are
defined.

### Typical Patterns

```scenic
x = Range(-1, 1)
y = Range(-1, 1)
obj = new Object at (x, y, 0)

variant = Uniform(*variants)
obj = new Item with variant variant
```

Distribution expressions can appear inside arithmetic expressions, but be clear
about independence: `x + Range(0, 1)` samples two random values unless they are
the same variable.

### Distributions and Control Flow

Sampled values can appear in expressions and specifiers, but should not control
top-level `if` / `while` logic.

## 8. Operators and Expressions

### Distance and Angles

```scenic
distance to car
distance from taxi to car
relative heading of car
relative heading of car from taxi
apparent heading of car
angle to car
altitude to plane
```

### Boolean and Region Checks

```scenic
ego can see car
car in road
car intersects obstacle
```

For `Object in Region`, the object must be completely contained in the region.

### Relative Operators

```scenic
(5, 5, 0) relative to (100, 200, 0)
(1, 2, 0) relative to ego
(-3, 0, 0) offset by ego.position
5 deg relative to 90 deg
```

Important ambiguity:

- `OP1 relative to OP2` is ambiguous when both are oriented points.
- Use explicit syntax like `OP1.position relative to OP2`.

### Bounding-Box Position Operators

```scenic
front of car
back left of car
top front right of car
bottom back left of car
```

These are useful for precise relative placement without manual geometry math.

## 9. Regions and Workspace

Common region classes:

- `RectangularRegion`
- `CircularRegion`
- `PolygonalRegion`
- `PolylineRegion`
- `BoxRegion`
- `SpheroidRegion`
- `CylinderRegion`
- `ConeRegion`
- `MeshRegion`
- `MeshSurfaceRegion`

Examples:

```scenic
roadPatch = RectangularRegion(Vector(0, 0, 0), 0, 10, 10)
workspace = BoxRegion(dimensions=(2, 2, 1), position=Vector(0, 0, 0.5))
```

All objects are constrained by the workspace or their explicit
`regionContainedIn`.

### Region Heuristic

If you are writing lots of manual x/y/z bound checks, consider whether the
scenario should instead define a region and sample or constrain objects against
that region directly.

## 10. Requirements

### Hard Requirements

```scenic
require car in road
require (distance from a to b) > 0.2
require not (a intersects b)
```

### Soft Requirements

```scenic
require[0.5] car2 can see ego
```

### Temporal Requirements

```scenic
require always ego.speed < 30
require eventually ego in goal
require next car in lane
require X until Y
require (always X) implies Y
```

### Practical Guidance

- Start with the minimum set of hard requirements needed.
- Large numbers of pairwise spacing constraints can easily cause rejection
  sampling failures.
- If sampling is slow, inspect requirements before changing code structure.

### Visibility Guidance

- `requireVisible` is a property-level control.
- `visible` / `not visible` are explicit specifiers.
- Do not conflate them.

## 11. Loops and Control-Flow Restrictions

This is a major Scenic failure mode and must be checked explicitly.

### Top-Level `for`

Top-level `for` loops execute at compile time, so their iterables must be fully
deterministic.

Valid:

```scenic
objs = []
for i in range(5):
    obj = new Object at (Range(-1, 1), Range(-1, 1), 0)
    objs.append(obj)
```

Invalid:

```scenic
n = DiscreteRange(2, 5)
for i in range(n):
    new Object
```

### Top-Level `while`

Do not rely on open-ended top-level `while` loops. Keep top-level control flow
deterministic and obviously terminating; in practice, deterministic `for` loops
and helper functions are the canonical style in Scenic examples and tutorials.

### Loop Patterns You Should Prefer

Bulk object creation:

```scenic
distractors = []
for i in range(5):
    d = new Object at Vector(Range(-1, 1), Range(-1, 1), 0)
    distractors.append(d)
```

Pairwise constraints:

```scenic
for i in range(len(distractors)):
    for j in range(i + 1, len(distractors)):
        require (distance from distractors[i] to distractors[j]) > 0.1
```

### Random Control Flow

At top level, do not put sampled values in `if` conditions or in `for` loop
bounds/iterables. Scenic's own docs call out control flow as the major
exception to "random values can be used almost everywhere."

Inside behaviors and runtime code, random values can participate in normal
runtime computation.

## 12. Important Gotchas

1. `requireVisible` defaults to `False` in Scenic 3.
2. Scenic classes may define methods, but most scenarios should still use
   classes primarily for property defaults.
3. Use `contained in` when the whole object must fit.
4. Do not assume backend coordinate conventions match Scenic.
5. `on region` and similar specifiers may affect orientation via
   `parentOrientation`.
6. Avoid ambiguous `relative to` expressions between two oriented points.
7. Sampling failures are often caused by requirements, region size, or object
   extents, not parser bugs.
8. Scenic is usually cleaner when written around regions and anchors instead of
   raw coordinate arithmetic everywhere.
