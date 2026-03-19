# Domains and Simulators

## Contents

1. Driving domain
2. Common simulator options
3. Example Scenic idioms
4. Compiler and repo notes

## 1. Driving Domain

The driving domain is Scenic's most mature built-in domain and is often the
best source of examples.

Typical setup:

```scenic
param map = localPath("path/to/map.xodr")
model scenic.domains.driving.model
```

Common built-in objects and concepts:

- `Car`
- `Pedestrian`
- `road`
- `intersection`
- `sidewalk`
- `shoulder`
- `curb`
- `roadDirection`
- `network`

Common driving behaviors and actions depend on the selected simulator model, but
common names include:

- `FollowLaneBehavior`
- `FollowTrajectoryBehavior`
- `LaneChangeBehavior`
- `DriveAvoidingCollisions`
- `WalkForwardBehavior`
- `SetThrottleAction`
- `SetBrakeAction`
- `SetSteerAction`
- `SetSpeedAction`
- `SetPositionAction`

Always confirm availability from the imported model file.

## 2. Common Simulator Options

Scenic supports or includes examples for:

- built-in Newtonian driving simulator
- CARLA
- GTA static scenes
- Webots
- MetaDrive
- X-Plane related integrations

Repo-specific Scenic deployments may add their own simulator models and wrapper
classes.

Practical rule:

- If the repo already imports `scenic.simulators.<name>.model`, follow that
  pattern.
- If the repo defines its own world model or simulator package, inspect that
  code instead of guessing from generic docs.

## 3. Example Scenic Idioms

These patterns are adapted from Scenic's built-in driving and sensor examples,
not from project-specific downstream repos.

### Badly Parked Car Pulling In

```scenic
behavior PullIntoRoad():
    while (distance from self to ego) > 15:
        wait
    do FollowLaneBehavior(laneToFollow=ego.lane)

ego = new Car with behavior DriveAvoidingCollisions(avoidance_threshold=5)
spot = new OrientedPoint on visible ego.laneGroup.curb
parkedCar = new Car left of spot by 0.5,
    facing Range(-20, 20) deg relative to roadDirection,
    with behavior PullIntoRoad
```

### Jaywalking Pedestrian

```scenic
behavior CrossRoad():
    while distance from self to ego > 15:
        wait
    take SetWalkingDirectionAction(self.heading), SetWalkingSpeedAction(1)

ego = new Car with behavior FollowLaneBehavior()
spot = new OrientedPoint on visible ego.laneGroup.curb
parkedCar = new Car right of spot by 1, with regionContainedIn None
new Pedestrian ahead of parkedCar by 3,
    facing 90 deg relative to parkedCar,
    with behavior CrossRoad()
```

### Sensor Recording

```scenic
lane = Uniform(*network.lanes)
spot = new OrientedPoint on lane.centerline

ego = new Car at spot, with behavior FollowLaneBehavior()
record ego.observations["front_ss"] every 0.5 seconds after 5 seconds to "frontss_{time}.jpg"
record ego.observations["front_rgb"] after 5 seconds to "frontrgb.mp4"
```

### Reusable Class with Random Defaults

```scenic
class RandomSphere(Object):
    position: new Point in workspace
    shape: SpheroidShape()
    width: Range(0.5, 2)
    length: Range(0.5, 2)
    height: Range(0.5, 2)
```

### Flexible Initial vs Nested Scenario Logic

```scenic
scenario FlexibleScenario():
    setup:
        if initial scenario:
            ego = new Car on road
        else:
            require ego in road
        new Pedestrian on visible sidewalk
```

## 4. Compiler and Repo Notes

Useful implementation facts:

- Scenic 3 uses a PEG grammar in `src/scenic/syntax/scenic.gram`.
- The parser generates a Scenic AST which is transformed into Python AST.
- Existing examples under `examples/` and tests under `tests/` are often the
  best local source of idiomatic syntax.

When you need to understand whether a syntax form is valid locally:

1. Search the repo's `examples/` and `tests/`.
2. Search `src/scenic/syntax/scenic.gram` and `docs/reference/`.
3. Only after that, consider broader external documentation.
