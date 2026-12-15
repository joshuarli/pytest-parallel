Prefix: PAR
Next: 22
### PAR-17 · P2 · Passing tests are reported as worker errors

- **Area:** result reporting
- **Where:** src/pytest_parallel/coordinator.py:_monitor, _reconcile_worker
- **Problem:** On laputa-systems/stuff b632aba9 with joshuarli-pytest-parallel 0.4.0, Python 3.15.2 and macOS arm64, `uv run --group dev pytest -q deploy/openorange/tests` reported 139 passed, 2 skipped and 13 errors, about one error per worker. Plain tests such as `test_lease.py::test_observe_cli_reads_identity_without_a_mutation_bound` showed `ERROR at setup` with `worker N failure (exit code 0)` and no traceback. The serial run with `-p no:parallel` reported 163 passed and 2 skipped. PR #39 fixed duplicate call reports from native subtests. The plain-test failure reported in PR #45 remains unverified on current main.
- **Recommendation:** Reproduce the plain-test failure on current main with fewer workers than tests. Capture each affected worker's final JSONL events and reconciled outcome, then add a regression test for the exact pass, fail and error counts across uneven worker assignments.
- **Fix with:** root-cause
- **Effort:** S

### PAR-15 · P3 · Benchmark representative suites and resource costs

- **Area:** benchmark coverage
- **Where:** benchmarks/run_benchmarks.py
- **Problem:** The synthetic CPU-trivial suites measure wall time only and do not represent real test workloads, aggregate process memory or CPU, attribution, tail latency, or a paired regression budget.
- **Recommendation:** Add a reproducible representative suite with completed-work and correctness oracles; measure process-tree resources and document profiling and paired host-gated comparisons.
- **Fix with:** bench-pyramid
- **Effort:** M

### PAR-16 · P3 · Strengthen benchmark preflight and result provenance

- **Area:** benchmark operability
- **Where:** benchmarks/bench.py; benchmarks/test_bench.py
- **Problem:** The entrypoint checks imports and `perf-gate-ready` availability, and records a timing verdict per workload. The summary discards the readiness commands' exit codes and output and omits exact tool versions and package artifact identity. Disk capacity and leftover processes are unchecked.
- **Recommendation:** Add selected-workload prerequisite and process checks, and retain readiness diagnostics and exact tool and artifact identity. Extend the existing missing-tool test to cover the new preflight failures before workload execution.
- **Fix with:** bench-pyramid
- **Effort:** M

### PAR-18 · P3 · Qualify worker stop and lifecycle coverage

- **Area:** worker lifecycle
- **Where:** src/pytest_parallel/coordinator.py:_monitor, _trigger_global_stop, _terminate_live_workers; tests/test_p0_correctness.py
- **Problem:** Existing tests cover both pytest stop conditions, worker exit during the drain, deadline escalation and final event replay. PR #42 caught 111 of 162 mutations in the three coordinator functions after simplifying the stop state. The remaining monitor cases and wider lifecycle decisions still need review for shutdown regressions.
- **Recommendation:** Review surviving mutations and exercise reachable stop, drain, supervision and cleanup behavior; classify equivalent cases and cover observable gaps.
- **Fix with:** test-audit
- **Effort:** M

### PAR-19 · P3 · Qualify mutation coverage for changed behavior

- **Area:** test quality
- **Where:** scripts/mutants_scheduling.py; src/pytest_parallel/coordinator.py; src/pytest_parallel/worker.py; src/pytest_parallel/network.py
- **Problem:** The repository ships a bounded scheduling mutation target. Other components have historical trials. The whole-change selector in PR #32 closed unmerged after an aggregate attempt exhausted its budget during the coordinator shard. The network trial lacked instrumented-source activation and timeout confirmation.
- **Recommendation:** Develop and qualify a bounded serial workflow covering changed and protected regions. Verify instrumented-source activation and classify survivors and timeouts. Recheck the deletion, uncovered-branch and documentation-only controls from PR #32 and finish its pending mixed-change execution control.
- **Fix with:** test-audit
- **Effort:** L

### PAR-20 · P4 · Qualify worker coverage on other platforms

- **Area:** coverage
- **Where:** tests/test_coverage.py; Makefile:coverage; .github/workflows/ci.yml
- **Problem:** The installed-wheel worker and branch oracle runs in the standard Linux and macOS CI test matrix. The separate raw worker-data check in `make coverage` was qualified on macOS and depends on coverage.py's data filename layout. Its Linux behavior and relevant supported plugin combinations remain unverified.
- **Recommendation:** Run `make coverage` on Linux and exercise relevant supported plugin combinations. Verify raw worker data before combining it and document any limitations.
- **Fix with:** test-audit
- **Effort:** M

### PAR-21 · P4 · Review typing escapes in correctness tests

- **Area:** test typing
- **Where:** tests/test_p0_correctness.py
- **Problem:** The soundness of typing escapes added in correctness tests has not been reviewed individually, so unsafe assumptions may be hidden from the type checker.
- **Recommendation:** Audit each relevant cast, Any annotation and suppression against its runtime contract and narrow or justify it where needed.
- **Fix with:** typing-audit
- **Effort:** S

