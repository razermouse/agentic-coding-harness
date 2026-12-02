# Testing rules

- **Tests are written with the code**, in the same task and branch. Never a
  follow-up task.
- **Every pure function has a unit test**, covering the happy path, boundary
  values, empty/invalid input and error paths.
- **User-visible flows have an e2e test** when the task asks for one; every
  new page gets an accessibility scan if the stack ships axe.
- **A test must be able to fail.** Before trusting a new test, see it fail
  without the change (or mutate the code and watch it go red). A scan that
  reads zero files passes identically to one that checked everything: assert
  a minimum count.
- **Test behavior, not implementation.** Assert what a caller or user
  observes, not private structure.
- **No real secrets, services or money in tests.** Use placeholders that the
  secret scan doesn't match, and stub external APIs.
- **Flaky is a bug.** Don't add retries to hide it. Capture the failing test
  name and its output (e.g. `test-results/`) before re-running, because the
  next run wipes them, then file a `fix-` task.
- **Pinned bugs** (`it.fails`, `test.fail`) assert a bug is still present.
  When one turns red because the bug got fixed, promote the assertion and
  delete the pin.
- Test commands: [`verification.md`](./verification.md).
