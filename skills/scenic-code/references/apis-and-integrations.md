# APIs and Integrations

## Contents

1. Python scenario APIs
2. Helper functions available in Scenic
3. Simulator integration interfaces
4. Serialization and replay
5. Validation and local source lookup
6. Integration debugging checklist

## 1. Python Scenario APIs

### Compile from File

```python
import scenic

scenario = scenic.scenarioFromFile(
    path="scene.scenic",
    params={"k": 3},
    model=None,
    scenario="Main",
    mode2D=False,
)
```

### Compile from String

```python
scenario = scenic.scenarioFromString(
    string="ego = new Object",
    params={},
    filename="<inline>",
)
```

### Generate a Scene

```python
scene, iterations = scenario.generate(maxIterations=2000, verbosity=0)
```

Important:

- `scene.objects` contains sampled objects.
- `scene.params` contains exposed parameter values.
- `scene.egoObject` is the ego object, if defined.
- Large `maxIterations` can be necessary for constraint-heavy scenes.

## 2. Helper Functions Available in Scenic

These are especially useful when authoring Scenic code.

### `localPath`

Resolves a path relative to the current Scenic file:

```scenic
param map = localPath("maps/town.xodr")
```

In Scenic 3 this returns a `pathlib.Path`, not a plain string.

### `resample`

Re-samples a distribution:

```scenic
x = Range(0, 1)
y = resample(x)
```

### `simulation()`

Returns the current simulation object inside dynamic behaviors and scenarios.

### Other Useful Built-ins

Top-level Scenic authoring also relies on normal Python helpers such as:

- `range`
- `len`
- `enumerate`
- `sum`
- `min`
- `max`

### `filter`

`filter` is especially useful when working around Scenic's restriction on
randomized top-level control flow. Use it to derive a non-random iterable or a
candidate set from a random list before sampling from that set.

## 3. Simulator Integration Interfaces

Scenic simulator integrations are built around `Simulator` and `Simulation`.

### Simulator Skeleton

```python
from scenic.core.simulators import Simulator

class MySimulator(Simulator):
    def createSimulation(self, scene, **kwargs):
        return MySimulation(scene, **kwargs)
```

### Simulation Skeleton

```python
from scenic.core.simulators import Simulation

class MySimulation(Simulation):
    def createObjectInSimulator(self, obj):
        ...

    def step(self):
        ...

    def getProperties(self, obj, properties):
        ...
```

Key methods:

- `createObjectInSimulator`
- `step`
- `getProperties`
- optional `setup`
- optional `destroy`
- optional action scheduling/execution hooks

### Dynamic Property Reminder

Dynamic properties are owned by the simulator at runtime. Do not try to
override them manually in places where Scenic expects the backend to provide the
truth each timestep.

## 4. Serialization and Replay

### Scene Serialization

```python
data = scenario.sceneToBytes(scene)
scene2 = scenario.sceneFromBytes(data)
```

### Simulation Serialization

```python
sim_data = scenario.simulationToBytes(simulation)
simulation2 = scenario.simulationFromBytes(sim_data)
```

### Replay

```python
replay_data = simulation.getReplay()
simulation2 = simulator.replay(scene, replay_data, maxSteps=300)
```

## 5. Validation and Local Source Lookup

Before assuming a syntax form or backend contract:

1. Search the target repo's `.scenic` files.
2. Search the Scenic repo `examples/` and `tests/`, especially:
   - `examples/driving/badlyParkedCarPullingIn.scenic`
   - `examples/driving/pedestrianJaywalking.scenic`
   - `examples/sensors/data_generation.scenic`
3. Search:
   - `Scenic/docs/reference/`
   - `Scenic/docs/tutorials/`
   - `Scenic/src/scenic/syntax/scenic.gram`
4. Then update the Scenic code or integration accordingly.

This skill is meant to reduce browser lookup, but local source inspection still
matters for repo-specific extensions and exact API contracts.

## 6. Integration Debugging Checklist

When Scenic code is correct but the backend behaves strangely, verify:

- coordinate frame semantics
- local-vs-global axes
- quaternion ordering
- image orientation / flipping
- object identifiers used by the backend
- which properties the backend actually updates each step
- whether the repo expects `mode2D=True`
- whether the repo overrides the model at compile time or the CLI

Never assume a particular backend convention without reading local code.
