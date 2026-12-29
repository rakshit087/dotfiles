---
name: build
description: Build one agreed slice with the least code that fully solves it. Use when there is a brief, ticket or clear instruction and code has to be written or changed in a repo. Not for deciding what to build (shape) or finding a bug's cause (debug).
---

# Build one slice

1. **Know the goal.** Read the brief or ticket and restate "done means" in one line. If there is none and the work is more than a small fix, stop and use `shape`.
2. **Look before writing.** Search for code that already does this or part of it. In your report, name what you searched for and what you reused.
3. **Write the check first** for each "done means" line, from the requirement and not from the code. Test through the public entry point (the route, the screen, the rule), with real parts where the repo already runs them. Do not mock our own code.
4. **Make the smallest change** that passes. Take the first of these that fully works: do not build it; remove something; use what the repo already has; use the language or platform; use an installed library; write the fewest clear lines. Short means less to read, never code that needs decoding.
5. **Read your own diff once** and delete what the goal does not need.
6. **Run** the repo's type check, linter and only the tests related to the change. CI runs the full suite; with no CI, run it once at the end.
7. **Prove it** with the product's `prove-…` skill, or by using the running app if there is none. Then, unless only text or layout changed, have a fresh subagent run `review`. Use a separate session or pane only when the user wants to watch it.

## Limits

- No options, fallbacks, settings, docs or refactoring nobody asked for.
- Small never means unsafe. Keep the checks on input from outside, the error handling that protects data, access rules and accessibility. Finish every caller and test the change touches.
- A shortcut with a known limit gets one comment: `shortcut: <the limit>, <when to replace it>`.
- One merge request does one thing. Past about 400 changed lines, not counting tests and generated files, stop and split it, or say why it cannot be split.
- Keep files under about 300 lines. Do not grow one that is already past that: put the new part in its own module.
- A module is used through its public entry point. Never reach into another module's tables or internals.
- Every write that can be sent twice (payments, points, messages, credits) carries an idempotency key.
- A data migration works with both the old and the new code, so a deploy can be rolled back.
- Fewer tests that check behaviour beat many that check wiring. Extend a test before adding one, and delete tests the change makes pointless.
- Comment only why, never what.

## Report

Done, Not done, Blocked, Next. Give the added and removed line counts, and say what was checked in the running app and what was not.
