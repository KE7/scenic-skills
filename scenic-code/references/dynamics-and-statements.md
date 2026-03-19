# Dynamics and Statements

## Contents

1. Statement categories
2. Behaviors
3. Monitors
4. Modular scenarios
5. Composition
6. Interrupts, preconditions, invariants
7. Temporal and termination statements
8. Override and runtime control
9. Mutation and recording
10. Dynamic gotchas

## 1. Statement Categories

Scenic supports:

- model selection
- imports
- parameter declarations
- requirements
- class definitions
- behavior definitions
- monitor definitions
- modular scenario definitions
- dynamic statements inside behaviors / scenarios / monitors
- override statements

Examples:

```scenic
model scenic.domains.driving.model
import myModule
param weather = "SUNNY"
require ego in road
```

## 2. Behaviors

Behaviors define how dynamic agents act over time.

### Basic Behavior

```scenic
behavior FollowLane():
    while True:
        take SetThrottleAction(0.5), SetSteerAction(0.0)
```

### Behavior with State

```scenic
behavior WaitThenDrive(threshold=15):
    while (distance from self to ego) > threshold:
        wait
    do FollowLane()
```

### Preconditions and Invariants

```scenic
behavior MergeInto(newLane):
    precondition: self.lane is not newLane
    invariant: self in road
    while True:
        take LaneChangeAction()
```

### Assignment

```scenic
ego = new Car with behavior FollowLane()
```

## 3. Monitors

Monitors watch executions and enforce runtime conditions.

```scenic
monitor LimitSpeed(car, limit=30):
    while True:
        require car.speed < limit
        wait
```

Attach a monitor:

```scenic
require monitor LimitSpeed(ego)
```

Monitors are useful for runtime checks that would be awkward or impossible as
static requirements.

## 4. Modular Scenarios

Modular scenarios support reusable setup and composition.

```scenic
scenario ParkedCar(gap=0.25):
    setup:
        spot = new OrientedPoint on visible ego.laneGroup.curb
        parkedCar = new Car left of spot by gap
```

Scenarios can expose state via `self`:

```scenic
scenario Placer():
    setup:
        self.obj = new Object
```

## 5. Composition

### Parallel

```scenic
compose:
    do ScenarioA(), ScenarioB()
```

### Sequential

```scenic
compose:
    do ScenarioA()
    do ScenarioB() for 30 seconds
```

### Choose

```scenic
compose:
    do choose ScenarioA, ScenarioB
    do choose {ScenarioA: 2, ScenarioB: 1}
```

### Shuffle

```scenic
compose:
    do shuffle ScenarioA, ScenarioB, ScenarioC
```

### Time-bounded or Condition-bounded

```scenic
compose:
    do FollowLane() until ego in goal
    do FollowLane() for 100 steps
```

Use either `until ...` or `for ...` on a single `do` statement. Do not stack
both modifiers on the same invocation.

Use composition when scenario structure should be reusable or when multiple
behaviors/scenarios must coordinate.

## 6. Interrupts, Preconditions, Invariants

### Try / Interrupt

```scenic
behavior Drive():
    try:
        do FollowLane()
    interrupt when self.distanceToClosest(Object) < 5:
        take SetBrakeAction(1)
```

Later interrupt clauses take precedence over earlier ones.

### Exception-style Recovery

```scenic
behavior SafeDrive():
    try:
        do Drive()
    except InvariantViolation:
        do RecoveryBehavior()
```

### Initial Scenario Guard

```scenic
scenario Flexible():
    setup:
        if initial scenario:
            ego = new Car on road
        else:
            require ego in road
```

## 7. Temporal and Termination Statements

### Wait

```scenic
wait
wait until ego in goal
```

### Termination

```scenic
terminate
terminate simulation
terminate when ego in goal
terminate simulation when crashDetected
terminate after 30 seconds
terminate after 100 steps
```

Use `terminate simulation when ...` when the whole run should end, not just the
current scenario.

## 8. Override and Runtime Control

### Override

Use `override` to temporarily change properties or behaviors in a sub-scenario.

```scenic
scenario ParkedCarPullingAheadOf(target):
    setup:
        override target with behavior FollowLaneAvoidingCollisions
```

### Abort

`abort` exits the innermost `try`/`interrupt` structure.

Use it when an interrupt handler should stop the current flow immediately.

## 9. Mutation and Recording

### Mutate

```scenic
mutate car1, car2 by 2
```

This adds mutation noise using Scenic's mutation system.

### Record

```scenic
record ego.position as egoPos
record initial ego.speed as startSpeed
record final (distance to goal) as finalDist
record ego.observations["front_rgb"] after 5 seconds to "frontrgb.mp4"
```

`record ... to ...` is useful for sensor outputs and file-backed artifacts.
The `every ...` and `after ...` clauses are canonical Scenic forms and are used
in the built-in sensor examples.

## 10. Dynamic Gotchas

1. Every loop in a behavior or monitor must yield with `take`, `wait`, or `do`.
2. Invariants are runtime checks; if they are too strong, they can kill runs.
3. `do choose` rejects the simulation if no eligible choice satisfies its
   preconditions.
4. `do shuffle` can also reject on deadlock if no remaining choice is runnable.
5. `take` is valid in behaviors only, not in monitors or `compose` blocks.
3. `override` is temporary within a sub-scenario's scope.
4. Distinguish `terminate` from `terminate simulation`.
5. `wait until ...` is often cleaner than hand-written polling loops.
6. Prefer scenario composition for reusable structure and behavior definitions
   for agent-local control logic.
