---
name: tdd-review-tests
description: Review whether unit tests distinguish correct behavior from plausible incorrect implementations and propose a concrete test for any gap.
---

# Review tests with counterexamples

If a language guide is provided, its **Review** section can illustrate how to turn an incorrect implementation into a concrete test case.

1. Read the behavior contract and relevant tests. Identify a plausible implementation that could satisfy their assertions while violating the contract. Consider applicable cases such as ignored input, a boundary, a dropped error, or an omitted effect.
2. Check that existing cases would accept the incorrect behavior and give a concrete input or scenario that exposes it. State what the contract requires and what the incorrect implementation would do. Mark a counterexample as reasoned unless it was observed in an actual run.
3. Propose a focused assertion at the public interface. Keep suggestions inside the stated contract. If the expected behavior is ambiguous, report the ambiguity rather than inventing a requirement.

Return the strongest actionable findings with the relevant test locations, or report that no concrete gap was found. Leave the working tree untouched so the review can run alongside implementation.

This review complements the test-first cycle in [Learn Go with Tests](https://quii.gitbook.io/learn-go-with-tests/) by checking whether tests provide meaningful feedback.
