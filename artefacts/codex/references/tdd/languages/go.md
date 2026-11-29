# Go: test-driven iteration

Adapt these examples to the project's module, Go version, and conventions. See [sources.md](../sources.md) for the approach and its sources.

## Tool loop

Inspect `go version`, `go.mod`, and `go.work` when present. Run commands from the relevant module:

```sh
go test ./path/to/package -run '^TestTotal$' -count=1
go test ./path/to/package
gofmt -w total.go total_test.go
go test ./...
```

Replace paths with actual project paths. Avoid passing a single file to `go test` when that excludes required package code. Use `-count=1` for an uncached observation. Follow project commands for multi-module workspaces and CI. Use the race detector for relevant concurrency changes when supported.

## Incremental example: total integer amounts

Contract: sum amounts expressed in cents; an empty collection totals zero. Overflow handling is outside this example and must be decided separately when a real contract requires it.

### Red

First create `total_test.go`:

```go
package amounts

import "testing"

func TestTotal(t *testing.T) {
    got := Total([]int{125, 275})
    if got != 400 {
        t.Errorf("Total([125 275]) = %d; want 400", got)
    }
}
```

Run the test. Initially, `Total` is undefined. Add only the compilation skeleton to `total.go` and run again:

```go
package amounts

func Total(cents []int) int { return 0 }
```

Expect an assertion failure: got 0, want 400. Observe it before implementing. These results are predictions until actually executed.

### Green and refactor

Use a small direct summation loop:

```go
package amounts

func Total(cents []int) int {
    total := 0
    for _, amount := range cents {
        total += amount
    }
    return total
}
```

Run the focused test and package tests. Review the implementation before adding another case; no forced refactoring is necessary.

Next add the empty-collection case and run it. It already passes with this implementation: acknowledge the additional coverage without introducing a bug to simulate red. Once both cases pass, group them if a table improves readability:

```go
func TestTotal(t *testing.T) {
    cases := []struct {
        name string
        cents []int
        want int
    }{
        {name: "two amounts", cents: []int{125, 275}, want: 400},
        {name: "empty", cents: []int{}, want: 0},
    }
    for _, tc := range cases {
        t.Run(tc.name, func(t *testing.T) {
            if got := Total(tc.cents); got != tc.want {
                t.Errorf("Total(%v) = %d; want %d", tc.cents, got, tc.want)
            }
        })
    }
}
```

Replace the original test rather than duplicating it, and retain its package and import declarations. Run the tests again after refactoring. Production code can remain unchanged when no improvement is justified. Introduce discounts, validation, or other requirements only when the task requests them.

### Review

With only the two-amount case, an implementation that always returns `400` would pass. An empty slice distinguishes it from the contract: the expected total is zero. Once that case exists, check for another concrete input if the tests could still miss an implementation that returns `400` for every nonempty slice.

## Idioms that improve feedback

- Use `*_test.go`, `TestXxx(t *testing.T)`, and descriptive subtest names.
- Prefer direct `testing` assertions unless the project uses another library. Include inputs, actual results, and expected results; use `%q` for strings.
- Use `t.Fatal` or `t.Fatalf` when a failed prerequisite prevents meaningful continuation, such as an unexpected error before consuming a result. Use `t.Error` or `t.Errorf` for checks that can continue.
- Mark assertion helpers with `t.Helper()`. Extract helpers when they simplify tests without hiding the contract.
- Use `errors.Is` or `errors.As` when error identity or type matters. Assert text only when it is contractual.
- Use tables for cases with shared structure and separate tests for distinct setups or behaviors. Add `t.Parallel()` only when cases are independent and capture semantics fit the project's Go version.
- Prefer `package x_test` when the exported API suffices, or follow established internal-package conventions. Do not export functions solely for testing.

## Boundaries and resources

An `io.Writer` parameter lets a receipt-writing function use `bytes.Buffer` in tests and a file in production. A parameter or constructor usually provides enough dependency injection.

Test error propagation when it belongs to the contract. A small writer double can return a sentinel error checked with `errors.Is`; a buffer only exercises successful output.

For HTTP handlers, use `httptest.NewRecorder` and `httptest.NewRequest`. A local `httptest.NewServer` can exercise client transport at a different scope. Unit tests should not require public services. Use `t.Cleanup()` and `t.TempDir()` for temporary resources, and observable synchronization instead of arbitrary sleeps.

For requested performance work, preserve behavior tests and use a representative Go benchmark. Compare equivalent runs before and after each optimization; faster-looking code is not measurement evidence.
