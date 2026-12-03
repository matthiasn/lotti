---
type: Convention
title: Testing conventions
description: "The rules that keep a single-threaded CI lane green — fake time, centralized mocks, teardown discipline, and tagged property tests."
resource: ../../test/README.md
tags: [convention, testing, fake-time, glados, ci, mutation-testing]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-11-28T18:00:00Z }
stale_after: 2027-05-28
sources:
  - id: test-readme
    resource: ../../test/README.md
    title: Test guidelines
    last_modified: 2026-11-28
  - id: agents-md
    resource: ../../AGENTS.md
    title: Repository guidelines
    last_modified: 2026-07-26
  - id: dart-test
    resource: ../../dart_test.yaml
    title: Test tags
    last_modified: 2026-07-22
---

# The constraint that shapes everything

**A test owns every process-wide resource it mutates.** A timer, stream
subscription, database handle or unconsumed Mocktail matcher can outlive its test
and break a later test in the same file or in an optimized local suite. Almost
every rule below exists because of that.

The repository's runner generates one sorted bundle for unannotated suites and
executes annotated suites separately, preserving their library metadata. Within
the bundle, tests share an isolate. The execution, sharding, tag enforcement,
reporting, and scheduled order checks are documented in
[`test/README.md`](../../test/README.md#local-commands).

Two consequences:

- **A leak's victim is order-sensitive.** It can break a later test in the same
  optimized shard or local suite.
- **Passing a file alone proves less than it looks.** CI and optimized local runs
  add shared process state across files.

Three process-wide singletons have already broken a bundled run, none of them
obvious from the file that failed:

| Resource | Trap | What to do instead |
|----------|------|--------------------|
| `PackageInfo` | `PackageInfo._fromPlatform` caches the first answer for the isolate, so mocking the platform channel in `setUpAll` only wins if your file runs first | `mockPackageInfo()` from `test/helpers/package_info.dart`, called in `setUp` |
| Loaded fonts | `loadAppFonts()` is irreversible and process-wide: after any file calls it, every later file lays text out with Inter rather than the wide test font | A test that asserts width-driven layout pins the fonts itself, so it reads the same either way — and describes what ships |
| GetIt | A file that registers a singleton and does not unregister it makes the *next* file's `registerSingleton` throw | `setUpTestGetIt()` / `tearDownTestGetIt()`, which reset before registering |

`test/flutter_test_config.dart` registers global teardown for exactly this
reason. It resets Mocktail's matcher state and restores the process-wide test
baseline for DevLogger, Google Fonts, Drift warnings, and GetIt's reassignment
policy after every test. Suite-owned GetIt registrations and resources still
belong to the suite that created them. [`test/README.md`](../../test/README.md)
carries the full account of the Mocktail case; do not re-derive it here.

# Fake time is mandatory

**Never use `Future.delayed()`, `sleep()`, or a real `Timer` in a test.** A real
delay is both slow and flaky, and under a single-threaded lane a pending timer
outlives its test.

- Unit and service tests involving timers, delays, retries or debounce use
  `fakeAsync`, with the repo's retry-time helpers.
- Widget tests prefer `tester.pump(duration)` over `pumpAndSettle()`.
  `pumpAndSettle` carries a 10-second default timeout and hangs when an animation
  never settles; use it only when every animation genuinely must complete, and
  never with a duration above one second.
- **`fakeAsync` does not fake real file I/O.** A test that touches the filesystem
  inside a fake zone will not advance the way it appears to.

**Dates are deterministic.** Never `DateTime.now()` — use a fixed date such as
`DateTime(2024, 3, 15)`, or inject `clock`. The only wall-clock exceptions are
the explicitly tagged `tutorial-video` drivers and `eval-live` model runs
documented in `test/README.md`.

# Shared infrastructure, not per-file improvisation

| Rule | Why |
|------|-----|
| **Mocks come from `test/mocks/mocks.dart`.** Never define one inline if it exists centrally; add it there first | An inline duplicate diverges from the real class signature and silently stops verifying anything |
| **Fallback values come from `test/helpers/fallbacks.dart`** | `registerFallbackValue` is global state; scattering it produces order-dependent failures |
| **Use `setUpTestGetIt()` / `tearDownTestGetIt()`** — never inline `getIt.isRegistered` / `unregister` boilerplate | GetIt is process-wide; a missed unregister leaks into the next test |
| **Use `makeTestableWidget()`** rather than ad-hoc `MaterialApp` / `ProviderScope` wrappers | Localization, media query and provider scoping have to match production |
| **Use the test data factories** where a feature has one | |
| **A repository test that must see what is really stored uses `RealJournalPersistence`** (`test/helpers/real_journal_persistence.dart`) — a real in-memory `JournalDb` behind a real `PersistenceLogic`, with outbox, notifications and search mocked; `setUp(persistenceLogic: ...)` takes a subclass for a seam inside a write | A mocked repository cannot keep a link, rebuild a write on a stored version or refuse a stale one |
| **A test of what a device commits and syncs uses `AgentTestDevice`** (`test/features/agents/agent_test_device.dart`) — a real in-memory agent database, `AgentRepository` and `AgentSyncService` per host, with the receive decision the sync processor applies, or the real `SyncEventProcessor` itself once attached (`receiveEnvelope`), so a receive test asserts on stored rows; a trace over several devices and generated delivery orders wraps them in `ReplicaNetwork` (`test/features/agents/sync/agent_replica_bench.dart`), and one that also needs the wake runtime in `WakeDevice` (`test/features/agents/wake/wake_device_bench.dart`) | Mocked repositories cannot roll back a transaction or keep a tombstone, which is exactly what multi-device regressions hinge on; the harness can fail a write before it is stored or the outbox after a commit, and place a local write between a receive's read and its write |

**Mocktail global-state hygiene** and **stubbing mixin-declared methods by
mirroring the production call shape** are both documented in `test/README.md` —
the second matters because a mixin method stubbed with the wrong shape compiles
and never matches.

# Structure

- **One test file per source file**, mirroring the path:
  `lib/features/foo/bar.dart` → `test/features/foo/bar_test.dart`. **Never split
  one source file's tests across multiple test files.**
- Keep tests DRY: extract pump/setup helpers when several tests share the same
  wrapping, extract stub helpers when the same `when(...)` appears three or more
  times, and use a `_TestBench` class when the shared setup is genuinely complex.
- **Parameterise varying inputs** rather than copy-pasting bodies for flag
  permutations.

# Quality bar

- **Every test must assert something meaningful.** `findsOneWidget` alone proves
  only that the tree built. Assert displayed content, a state change after an
  interaction, a callback invocation, or error handling.
- **No constructor smoke tests.** Instantiating an object and checking `isNotNull`
  has zero value.
- **Mock setup must not dwarf the test.** A hundred lines of setup for five lines
  of assertion means the test is testing the wrong thing or needs a shared helper.

## Async lifecycle contracts

A shutdown test must prove that pending work **completes** before its resources
are disposed. Call counts and `verifyInOrder` only establish invocation order;
they can pass when an `await` is removed. Hold each asynchronous stage open with
a `Completer`, assert that shutdown and later stages remain pending, then release
it and verify the next stage. Include asynchronous errors to prove cleanup still
reaches the remaining resources. The queue coordinator's
[`lifecycle.dart`](../../test/features/sync/queue/queue_pipeline_coordinator_cases/lifecycle.dart)
scenarios exercise this contract and exact retry/timeout boundaries under fake
time.

## The vacuous-pass traps

A regression test that passes with the fix **reverted** is not a regression test.
Always re-run it against the broken state. Three specific traps have bitten this
repo:

- Offstage slivers hide from `find.byType`.
- An `AsyncLoading` with a previous value seeds baselines for free, so a
  stale-while-revalidate assertion can pass without the fix.
- Clamped or fixed-height scenarios assert nothing about the thing under test.

For a whole suite, mutation testing is that same check at scale: break the
source one mutant at a time and see which tests notice (below).

# Property-based tests

Glados property tests are expected for pure and logic-heavy code, not just
examples — and **tagging is mandatory**. `dart_test.yaml` declares `glados`,
`performance`, `eval-live` and `tutorial-video` tags so the fast default lane can
exclude the slow ones and CI can run them on their own step.

An untagged property test lands in the fast lane and slows every run.

## Sync merges: generate the histories

A property over a sync merge must generate **histories that can happen**, not
clocks picked by hand: hosts with host-global counters (other entities spend
them too) and wall clocks minutes apart, each write built on the row its host
holds and resolved through the real write path, versions synced in any order.
Hand-picked clocks are easy to make impossible, and a property over impossible
inputs either fails for no reason or passes for one.
[`RealisticHistory`](../../test/helpers/realistic_history.dart) generates
them; [`agent_entity_convergence_test.dart`](../../test/features/agents/sync/agent_entity_convergence_test.dart)
(ADR 0178) and
[`journal_db_convergence_test.dart`](../../test/database/journal_db_convergence_test.dart)
use it, the latter on one in-memory store per device, a fresh entity per run.
Three rules learned the hard way:

- **Each mutation mirrors a real writer, or calls it.** Most of its failures
  were mutations no writer makes: check the writer's guards (which statuses it
  acts from, which fields it clears) before calling a divergence a bug.
- **Converging is not enough.** A merge that keeps one side's counter
  converges and loses the other's increments; assert that nothing written is
  lost as well.
- **Content labels are random.** Names in write order make content order
  follow causality and hide exactly the bugs a content tie-break can have.

# Mutation testing

**Line coverage says a line ran; it does not say any test would notice the line
being wrong.** Mutation testing changes the source in one place at a time — a
`>=` to `>`, a `true` to `false`, a call removed — runs the file's tests, and
reports each change no test caught as a *survivor*. A file at full line coverage
here let 22 of 50 mutants through: a getter that every test executed and none
asserted.

Use it **per file, by hand, to find specific gaps**:

- before and after rewriting a suite, to show the rewrite lost nothing;
- when a source file's tests feel thin, to find what they miss;
- to show each test of a suite can fail at all (the per-test check in
  [`test/README.md`](../../test/README.md#mutation-testing-with-dart_mutant)).

**Not as a CI gate and not over the whole repository.** A widget file loses
points for every padding value and widget key no test asserts, and a log line is
a mutant too: a raw score mostly measures noise. At roughly three seconds per
mutant a single file takes minutes, so a run is a deliberate step, not a lane.

**Read the survivors, not the score.** Each survivor is one of:

| Kind | Example | What to do |
|------|---------|------------|
| A real gap | `>=` → `>` on a threshold; a whole getter untested | Write the test that fails on it |
| Equivalent | an initial value the first use overwrites; an early return that builds the same value as the long path | Nothing; say so if it is not obvious |
| Noise | log and trace strings, widget padding, elevation, keys | Nothing |
| Covered elsewhere | behaviour a different test file exercises | Nothing; the tool runs the mirrored test file only |

An equivalent mutant in production code can also mean the code is redundant:
remove it rather than test it.

The tool is **`dart_mutant`**. It builds mutants from the syntax tree, drops the
ones that do not compile before running anything, compiles a file's tests once
with every mutant built in, and picks the tests by the one-test-file-per-source
rule this repository already follows. `mutation_test`, which mutates by text
rule, also runs here but is about four times slower and misses most of what
`dart_mutant` finds. How to run it, including why it cannot be a dev dependency,
is in [`test/README.md`](../../test/README.md#mutation-testing-with-dart_mutant).

# Time-driven UI

Any visible count-up or countdown **must use tabular figures and stable
geometry**, so digit changes, minute/hour transitions and format-length changes do
not move adjacent controls or trigger responsive reflow. Reserve space for the
supported format, or isolate the changing label inside a fixed region.

**Add a deterministic widget regression test** that crosses representative digit
and format boundaries and asserts the timer and its neighbours keep the same size
and position. Examples of this discipline in practice:
[the agent automation row](../features/agents/ui-surfaces.md).

# Running them

**Locally, run the test files for the source files you actually touched.**
`fvm flutter test <path/to/one_test.dart>` — that is the unit of work, not the
directory it sits in.

**Not the whole suite, and not a whole feature either.** A single feature's suite
— `agents` is the clearest case — runs for many minutes locally, and worse inside
a Linux VM, which is long enough to stall the work the tests exist to protect.
CI is both faster and free of your machine: the Linux lane shards
the standard test lane **ten ways** across parallel matrix jobs. Push, keep working,
read the result when it lands.

Two exceptions, and only two: when someone asks for a broader run, and when a
change's blast radius genuinely cannot be bounded to the files you touched — a
shared test helper, a `getIt` registration, a design-system token. Even then,
prefer letting CI do the sweep.

`make coverage` builds the HTML report when you genuinely need it.
