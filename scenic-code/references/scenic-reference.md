# Scenic Reference

## Contents

This skill is intentionally exhaustive. Use the files below instead of web
search unless the repo has custom Scenic extensions not covered here.

1. `core-language.md`
   Covers Scenic concepts, types, class model, specifiers, distributions,
   operators, regions, requirements, loops, and core gotchas.
2. `dynamics-and-statements.md`
   Covers statements, behaviors, monitors, modular scenarios, composition,
   interrupts, temporal logic, recording, mutation, and runtime semantics.
3. `apis-and-integrations.md`
   Covers Python APIs, helper functions, simulator bridge interfaces,
   serialization, replay, and backend verification.
4. `domains-and-simulators.md`
   Covers the driving domain, simulator support, example patterns, and
   implementation-oriented notes.

## Quick Rules

- Scenic is a probabilistic language layered on Python.
- Use `new ClassName ...` for object creation.
- Scenic classes support property defaults and may also define Python-style
  attributes and methods.
- `requireVisible` defaults to `False` in Scenic 3.
- Top-level `for` loops execute at compile time, so their iterables must be
  deterministic.
- Top-level control flow must be deterministic and terminate during scenario
  construction.
- In behaviors and monitors, loops must yield with `take`, `wait`, or `do`.
- Do not assume repo-specific world models or simulator conventions.
