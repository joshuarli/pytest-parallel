Prefix: PAR
Next: 23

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

### PAR-22 · P3 · Balance by recorded durations and shard across CI jobs

- **Area:** Scheduling
- **Where:** --parallel-balance=count, pytest_parallel_file_weight, --parallel-plan
- **Problem:** The fleet CI target (laputa-systems/stuff roadmap, CI optimization, 2026-12-18) asks for test shards balanced by measured duration, and for Python to shard through pytest-parallel instead of pytest-xdist. Today `count` weights a file by its test count unless each repository writes a `pytest_parallel_file_weight` hook, and the plan covers the workers of one process only: there is no way to split a suite across CI jobs with the same plan, so a repository that needs job shards has no owned path.
- **Recommendation:** Add a duration source for weights (for example a JSON durations file written by a previous run, with test count as the fallback for unknown files) and a job-level partition (`--shard=I/N`) that applies the same largest-first plan across jobs, then the worker plan inside each job. Acceptance: `--parallel-plan=json` reports per-shard weight and imbalance; a test proves the union of `--shard=1/N`..`N/N` collects every item exactly once, including a newly added file with no recorded duration; a failure in any shard exits nonzero.
- **Fix with:** none
- **Effort:** M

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

