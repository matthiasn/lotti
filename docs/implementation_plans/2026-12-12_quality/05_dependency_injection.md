# 5. Make high-impact dependencies explicit

**Contract.** A caller can exercise task creation and skill execution with
known collaborators, including failure paths. Profile replacement must never
leave a service holding the previous profile's database.

## Migration order

| Candidate | Lookups | Registration checks | First boundary to isolate |
| --- | ---: | ---: | --- |
| [Journal creation](../../../lib/features/journal/create/create_entry.dart) | 17 | 1 | Task persistence, indexing and project association |
| [Skill inference](../../../lib/features/ai/services/skill_inference_runner.dart) | 6 | 3 | Attribution lifecycle and notifications |
| [Profile switching](../../../lib/features/profiles/service/profile_switcher.dart) | 5 | 4 | Profile lifetime and service resolution |
| [Task filters](../../../lib/features/tasks/ui/filtering/task_filter_modal.dart) | 6 | 3 | Querying and error reporting |
| [Backfill statistics](../../../lib/features/sync/state/backfill_stats_controller.dart) | 8 | 0 | Loading counts |
| [Project repository](../../../lib/logic/repositories/project_repository.dart) | 7 | 1 | Repository collaborators |

## Implementation

1. Start with one journal operation. Characterize inherited categories,
   linking, indexing and failed persistence in the [existing tests](../../../test/features/journal/create/create_entry_test.dart).
   Inject only the collaborators the operation needs. Resolve them at the
   existing profile composition boundary. Remove the fallback construction
   path when all callers have moved.
2. In a separate change, inject notification and attribution collaborators
   into the runner. Model disabled attribution explicitly. Exercise enabled,
   absent and failing attribution through the [runner tests](../../../test/features/ai/services/skill_inference_runner_test.dart).
3. Recount after each change. Use the other candidates as a queue, checking
   active ownership and churn before starting each one. Coordinate profile
   switching changes with [restore work](03_restore_commit.md).

## Acceptance

New tests pass using the shared harness without registering the removed
dependencies globally. Verify persistence results, notification recipients,
attribution completion on failure and disposal on profile replacement.
The [baseline](../../../tool/di/baseline.json) shrinks in the migrated files.
Run `make getit_check` and `make layer_check`. Reject migrations that merely
move the lookups into another feature file or a generic service bag.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
