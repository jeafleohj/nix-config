---
name: tdd-iterate
description: Apply small test-driven cycles to implement behavior, fix bugs, and improve code and tests. Use for red-green-refactor work or guided TDD practice. Includes language-independent guidance and Go examples based on Learn Go with Tests. Excludes purely editorial changes.
---

# TDD Iterate

Follow the incremental rhythm of *Learn Go with Tests*: write one test, observe its failure, make it pass with the smallest useful implementation, then improve code and tests while they remain green. Let concrete examples drive the design.

## Establish the starting point

- Read project instructions, relevant code and tests, language versions, and test commands. Preserve project conventions and unrelated local changes.
- Express the next observable behavior through inputs, outputs, errors, or effects. Resolve ambiguity from context; ask when interpretations would materially change the contract.
- Run relevant existing tests as a baseline. Separate pre-existing failures and environment problems from regressions caused by the change.
- Keep a short list of pending examples and select one small behavior at a time. Avoid writing the entire test suite or implementation upfront.
- For Go, read [references/go.md](references/go.md). For other languages, apply the same cycle using the project's tools and idioms.

## Iterate: red → green → refactor

### 1. Write one test and observe the failure

Express the behavior through the API a consumer would use. Run the focused test and inspect the reason for failure and the usefulness of its message.

A missing function or type can be the first expected failure. Add only enough structure to compile, then run again to observe the missing behavior. Accidental syntax, dependency, or environment errors do not establish a behavioral failure.

If the test already passes, investigate whether the behavior exists or the assertion does not distinguish it. Keep useful additional coverage without manufacturing a failure.

### 2. Write the smallest useful implementation

Make the current test pass, then run nearby tests. Keep the change local. Defer speculative abstractions, extra features, and cleanup until green.

A simple constant can be a legitimate first implementation for the current example; another meaningful example can drive generalization. Do not add branches that detect the test environment or weaken assertions to obtain green. Correct a mistaken test only with evidence from the contract.

### 3. Refactor while green

Review production code and tests before starting the next behavior. Improve names, duplication, responsibilities, and language idioms where a concrete improvement exists. Make one coherent refactoring at a time and rerun affected tests.

Preserve the observable contract. Keep tests readable with clear failure messages. It is valid to conclude that no refactoring is needed.

### 4. Choose the next example

Select the smallest remaining distinction: another input, a boundary, an error, or an effect. Repeat until the requested behavior is covered. Add requirements only when they belong to the task.

Interpret each test run before making the next change. Avoid batching unverified behaviors or moving directly from a failing test to a broad redesign.

## Adapt to the task

- **Bug fix:** reproduce the defect with a regression test before fixing it; retain the test.
- **Existing-code refactor:** check that existing tests protect the affected behavior. Add characterization only where needed. Start in green when the safety net exists; no artificial red phase is necessary.
- **Test improvement:** preserve meaningful coverage while improving clarity, isolation, or diagnostics. Additional coverage may pass immediately.
- **Performance optimization:** protect behavior and establish a representative measurement. Make one change, rerun tests, and compare equivalent measurements. Claim performance improvements only when results support them.
- **Unavailable test environment:** resolve it within scope or state what remains unverified. Continue only with changes justified by available evidence; explain the blocker when it prevents a sound decision.

## Choose useful tests

- Assert public behavior and meaningful effects rather than private methods or incidental internal structure. A unit can include several fast, real collaborators.
- Keep tests deterministic by controlling time, randomness, storage, and network access at relevant boundaries.
- Prefer simple real values. Use small doubles for costly or nondeterministic boundaries; assert interactions only when occurrence or order is contractual.
- Compare errors by identity or type when appropriate; compare text when wording is contractual.
- Use integration tests when the risk lies in real component wiring. Choose test scope according to what it must demonstrate.
- Add cases that distinguish requirements or catch plausible regressions. Coverage percentages and redundant assertions are not goals.

## Communicate and finish

For delegated implementation, complete successive cycles without asking for confirmation after each step. Briefly explain significant red, green, and refactor decisions. For guided practice, offer one test or hint and let the learner attempt the next step; provide a full demonstration when requested. Match explanations to the user's language and experience.

Run affected tests and relevant broader project checks before completion. Report behavior changes, meaningful refactoring, commands actually run, and verification gaps. Distinguish observed results from expected results; never claim an unobserved red phase or a full-suite pass after running only one test.

## Source and maintenance

Read [references/sources.md](references/sources.md) when reviewing provenance or maintaining this skill. Additional sources and language references are optional maintenance work, not part of every coding task.
