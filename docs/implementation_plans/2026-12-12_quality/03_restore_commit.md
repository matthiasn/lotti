# 3. Commit a restore before the profile becomes available

**Contract.** When the app reports a completed switch, a fresh process must
keep the verified profile. An interrupted restore must leave one recoverable
profile. The journal decides which one.

## Implementation

1. Split [root swap commitment](../../../lib/features/backup_restore/service/profile_root_swap.dart)
   into a durable marker and idempotent cleanup. Validate the restore ID and
   phase before marking it committed. Keep existing journal formats readable.
2. Have the [coordinator](../../../lib/features/backup_restore/service/profile_restore_coordinator.dart)
   verify the restarted databases and write the marker inside the guarded
   restart callback, before [the switcher](../../../lib/features/profiles/service/profile_switcher.dart)
   signals completion or accepts another lifecycle operation.
3. On a failed marker write, reread the journal. Roll back only a confirmed
   uncommitted swap, after closing the rejected generation. If the outcome
   cannot be established, leave the profile closed for recovery. Never undo
   a confirmed commit because cleanup failed.
4. Run cleanup after commitment. Log a cleanup failure, retain enough journal
   state for launch recovery and distinguish it from a failed restore. Keep
   ordinary backup and profile switching behavior unchanged.

## Fault matrix

| Injected interruption | Required result after [startup recovery](../../../lib/main.dart) |
| --- | --- |
| Verification or marker write fails before publication | Original profile restored, no success signal for the rejected generation |
| Marker published, process exits before completion callback | Verified profile retained |
| Original directory deletion fails | Verified profile retained and cleanup can resume |
| Journal unreadable | Stop without deleting either copy |

## Acceptance

Use the [swap](../../../test/features/backup_restore/service/profile_root_swap_test.dart),
[coordinator](../../../test/features/backup_restore/service/profile_restore_coordinator_test.dart)
and [switcher](../../../test/features/profiles/service/profile_switcher_test.dart)
tests. Hold the marker write open and assert the profile is unavailable
and a second operation cannot enter. At each interruption recreate the swap
from disk and recover twice. Check distinct database rows and media bytes in
both fixtures. Add a write after success and prove it survives relaunch.
Complete a synthetic bundle-to-relaunch drill before enabling a restore UI.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
