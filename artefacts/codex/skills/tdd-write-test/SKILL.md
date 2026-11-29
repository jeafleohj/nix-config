---
name: tdd-write-test
description: Write and run one focused unit test for an observable behavior before implementing it, including regression tests that reproduce a reported bug.
---

# Write the next TDD test

If a language guide is provided, its **Red** section can illustrate how to run the focused test and observe a meaningful failure.

1. Identify the behavior, a representative input, and the expected result or effect. Read the relevant project instructions and nearby tests. Run the affected existing tests if a baseline is unavailable and record any pre-existing failures.
2. Add one test at the interface a caller would use. Reuse the project's test conventions. Control nondeterministic dependencies where needed and make the failure identify the input, actual result, and expected result.
3. Run the focused test. If the new API is missing, add only the structure needed to compile and rerun to observe the behavioral failure. Treat unrelated build, runner, and dependency errors as blockers to observing red.
4. If the test passes immediately, inspect whether the behavior already exists or the assertion also accepts incorrect behavior. Retain useful coverage without manufacturing a failure.

Hand off the test location, behavior, command, observed result, and any blocker. Identify any compilation scaffold added to production code.

This phase adapts the test-first step in [Learn Go with Tests, Hello, World](https://quii.gitbook.io/learn-go-with-tests/go-fundamentals/hello-world#discipline).
