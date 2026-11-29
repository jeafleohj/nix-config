# Sources and maintenance

The TDD agent and its phase skills adapt the test-first cycle from Chris James (quii), [Learn Go with Tests](https://quii.gitbook.io/learn-go-with-tests). The examples in this directory are original.

## Reference map

- [Hello, World](https://github.com/quii/learn-go-with-tests/blob/main/hello-world.md): observe a useful failing test, write the smallest implementation, then refactor code and tests before introducing the next behavior. This is the source for the iteration rhythm.
- [Dependency Injection](https://github.com/quii/learn-go-with-tests/blob/main/dependency-injection.md): use a small boundary such as `io.Writer` to make behavior testable without a dependency injection framework.
- [Mocking](https://quii.gitbook.io/learn-go-with-tests/go-fundamentals/mocking): use test doubles purposefully and avoid coupling tests to incidental implementation details.
- [Why unit tests and how to make them work for you](https://quii.gitbook.io/learn-go-with-tests/meta/why): use tests as feedback and support for refactoring.

The Hello, World chapter's iteration guidance was checked against the official repository on September 6, 2026. Scope boundaries, handling pre-existing failures, and distinguishing observed evidence are agent-specific adaptations.

## Improve through concrete cases

When maintaining an instruction, identify a realistic request it handles poorly or ambiguously. Define the expected decision or outcome before revising it. Evaluate the current version, make a focused change, then reassess that case and relevant regression cases.

Useful cases include a new behavior, a reproducible bug, an already-protected refactor, a test that already passes, and an unavailable runner. Judge decisions and results rather than exact phrasing. Distinguish reasoned review from an actual agent execution.

If another source is added, record its link and the specific idea it contributes. Add a separate reference only when substantial conditional material justifies it.
