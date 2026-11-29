---
name: tdd-implement
description: Implement the smallest change that passes a TDD test with an observed behavioral failure, then refactor with the affected tests green.
---

# Make the test pass and refactor

If a language guide is provided, its **Green and refactor** section can illustrate the smallest implementation and a refactor backed by passing tests.

1. Read the test, the expected behavior, and the observed failure. If that failure has not been verified on the current code, run the focused test before changing the implementation. For a refactor already covered by tests, verify the green baseline instead.
2. Implement the smallest change that satisfies the example and preserves existing behavior. Keep assertions intact unless there is evidence they misstate the contract. Run the focused test, then the affected tests.
3. With the affected tests passing, refactor production code or tests only where it makes them clearer. Keep each refactor small and rerun the affected tests. Defer additional behaviors to the next cycle.

Hand off the behavior implemented, any refactor, commands and observed results, and verification gaps.

This phase adapts the green and refactor steps in [Learn Go with Tests, Hello, World](https://quii.gitbook.io/learn-go-with-tests/go-fundamentals/hello-world#discipline).
