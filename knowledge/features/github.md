---
type: Feature Module
title: GitHub pull requests
description: Pull requests linked to tasks as journal entries carrying a server-stamped snapshot, refreshed whenever they enter a task context, merged deterministically across devices, and the only basis for PR-driven checklist suggestions.
resource: ../../lib/features/github
tags: [github, pull-requests, tasks, sync, agents, tla]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-29T23:00:00Z }
stale_after: 2027-03-26
sources:
  - id: spec
    resource: ../../specs/tla/PullRequestSnapshot.tla
    title: PullRequestSnapshot — the design model this feature conforms to
  - id: lean-concurrent-merge
    resource: ../../specs/lean/LottiMerge/ConcurrentMerge.lean
    title: Lean proof that the concurrent-version merge converges in any arrival order
    last_modified: 2026-11-30
  - id: assignment-spec
    resource: ../../specs/tla/PullRequestAssignment.tla
    title: PullRequestAssignment — which task a pull request belongs to, and the picker
  - id: picker
    resource: ../../lib/features/github/ui/link_pull_request_modal.dart
    title: The link modal — the open pull request picker and the pasted URL
  - id: spec-readme
    resource: ../../specs/tla/README.md
    title: Configurations, properties and the counterexample behind each design switch
  - id: journal-entities
    resource: ../../lib/classes/journal_entities.dart
    title: JournalEntity — the union the pull-request variant joins
  - id: write-decision
    resource: ../../lib/database/database_entity_ops.dart
    title: updateJournalEntity — the journal write decision and its concurrent-version merges
  - id: categories
    resource: ../../lib/classes/entity_definitions.dart
    title: CategoryDefinition — where a repository is assigned
  - id: secure-storage
    resource: ../../lib/services/secure_storage.dart
    title: SecureStorage — the device keystore the token lives in
  - id: skill-prompt
    resource: ../../lib/features/ai/helpers/skill_prompt_builder.dart
    title: SkillPromptBuilder — the coding-prompt context
  - id: agent-context
    resource: ../../lib/features/agents/workflow/task_agent_context_builder.dart
    title: TaskAgentContextBuilder — the task-agent wake context
  - id: client
    resource: ../../lib/features/github/api/github_client.dart
    title: GitHubClient — REST reads, one GraphQL size query, server stamps, typed failures, rate-limit block, ETags
  - id: repository
    resource: ../../lib/features/github/repository/pull_request_repository.dart
    title: PullRequestRepository — link, unlink, and persistObservation through writeOnStored
  - id: token-template
    resource: ../../lib/features/github/domain/github_token_template.dart
    title: gitHubTokenTemplateUri — GitHub's token form, pre-filled with the read-only permissions the client needs
  - id: settings-page
    resource: ../../lib/features/github/ui/github_settings_page.dart
    title: GitHubSettingsBody — connect with a token, create one on GitHub, send it to the other devices
  - id: write-rule
    resource: ../../lib/features/github/domain/pull_request_write_rule.dart
    title: shouldWritePullRequestObservation — Persist's write rule
  - id: section
    resource: ../../lib/features/github/ui/task_pull_requests_section.dart
    title: TaskPullRequestsSection — the task's pull request card
  - id: card
    resource: ../../lib/features/github/ui/pull_requests_card.dart
    title: PullRequestRowList, the divided rows the task page and the companion share, and the companion's card
    last_modified: 2026-11-12
  - id: providers
    resource: ../../lib/features/github/state/github_providers.dart
    title: The token status, whether tracking is available, and whether a task tracks pull requests
    last_modified: 2026-12-13
  - id: track-item
    resource: ../../lib/features/github/ui/link_pull_request_item.dart
    title: LinkPullRequestItem — the pull request row of a task's Add sheet
  - id: task-data
    resource: ../../lib/classes/task.dart
    title: TaskData.tracksPullRequests and the joins that keep it on
  - id: summarizer
    resource: ../../lib/features/github/service/pull_request_summarizer.dart
    title: PullRequestSummarizer — a pull request's one-liner and TL;DR, automatic or asked for
  - id: image-fetcher
    resource: ../../lib/features/github/service/pull_request_image_fetcher.dart
    title: PullRequestImageFetcher — a description's images, https only, fetched once each
  - id: image-attacher
    resource: ../../lib/features/github/service/pull_request_image_attacher.dart
    title: PullRequestImageAttacher — a description's image recorded on the task as a pasted picture
  - id: image
    resource: ../../lib/features/github/ui/pull_request_image.dart
    title: PullRequestImage — one image of a description, with the viewer and Add to task
  - id: summary
    resource: ../../lib/features/github/domain/pull_request_summary.dart
    title: PullRequestSummary and pullRequestSummaryInput — a summary's tiers, and what it is written from and matched by
  - id: summary-tool
    resource: ../../lib/features/github/service/pull_request_summary_tool.dart
    title: publish_pull_request_summary — the tool a summary comes back through
  - id: details
    resource: ../../lib/features/github/ui/pull_request_details_modal.dart
    title: PullRequestDetails — a pull request's summary, description and way to GitHub
  - id: link-suggestions
    resource: ../../lib/features/github/service/pull_request_link_suggestions.dart
    title: PullRequestLinkSuggestions — the task agent's unlinked pull requests and confirmed links
---

A task can link the GitHub pull requests that implement it. Lotti fetches
their state from the GitHub REST API with the user's own token, keeps a
snapshot of each in the journal, and puts it into every task context it
builds: the coding prompt, and the task agent's wake, whose checklist
proposals the user confirms. That closes the loop that used to run through
screenshots of the pull request page.

**Status: partly built.** The models are
[`PullRequestSnapshot` and `PullRequestAssignment`](../../specs/tla/README.md)
in `specs/tla/`; the code conforms to them, and their headers name the class
that implements each action. Built: the entry and its merge, the token and
the client, linking by URL or from the picker, a pull request serving a
second task only once the user confirms it, a
category's repository, the refresh, the task's card and each pull
request's details, the pull requests in coding prompts and task-agent wakes,
the task agent suggesting an unlinked pull request that matches its task,
and a two-tier summary of each — a one-liner in the task, a TL;DR in its
contexts, where a merged or closed one is shown in brief. Nothing is behind a config flag: a task shows the
feature once the user turns pull request tracking on for it, which is
offered while this device holds a token GitHub accepts. Still
design: a project's
repository overriding its category's, and recording which checklist items a
coding prompt targeted.

# The entry

A linked pull request is a journal entry, `JournalEntity.pullRequest`
(`PullRequestEntry`), linked from its task with a basic entry link, so it
inherits the task's category and privacy like any child entry. It syncs like
any journal entry: a device without a token still shows what a device with one
last saw, labelled with when.

```text
PullRequestData
  owner, repo, number          identity, fixed when linked
  snapshot?                    null until the first successful refresh

PullRequestSnapshot
  observedAt                   server time of the read (the response's Date header), UTC
  createdAt?                   when it was opened on GitHub, UTC; absent in snapshots
                               stored before it was read, and never in the digest
  title, body                  the description, Markdown
  status                       open | closed | merged      (+ draft flag)
  htmlUrl, headSha, headRef, baseRef, authorLogin
  mergedAt?, closedAt?
  mergeability                 clean | conflicting | behind | blocked | unknown
  checks                       rollup passing | failing | pending | none,
                               counts, the names of failing checks (capped),
                               checkRunsHidden when the token may not read
                               check runs (absent otherwise)
  review                       approved | changesRequested | pending | none,
                               approval and change-request counts
  additions?, deletions?, changedFiles?, commits?
  comments?, reviewComments?   the conversation's and the reviews' comment counts;
                               absent until read, and never in the digest
```

The database row's type is `PullRequest`, and its subtype is
`owner/repo#number`, lower-cased, so the link path can refuse a duplicate
with an indexed lookup. One entry per task and pull request: linking the same
pull request to two tasks makes two entries, which share nothing.

Two devices that link the same pull request to a task before they sync each
create an entry, and sync keeps both. `distinctPullRequests` decides which
one every device shows and refreshes — the lowest id, the same everywhere —
and unlinking deletes every live entry of that pull request on the task, so
the hidden one cannot reappear. A deterministic id would merge the two
instead, but would make a re-link revive an unlinked entry, which the model's
`UnlinkIsFinal` rules out.

# Ordering observations

Two observations of one pull request are ordered by a key, highest first:

1. `observedAt` — the server's clock, which every device shares. Device clocks
   disagree; a device whose clock runs ahead would otherwise win every merge
   until real time caught up.
2. merged before anything else — `Date` has one-second resolution, so two
   reads in one second can differ, and a merge is final: within a second a
   merged observation is the later one.
3. a digest of the snapshot without `observedAt`, `createdAt` and the comment
   counts: SHA-256 over the provenance feature's `canonicalJson`. It carries no recency at all; it only makes the
   order total, so that every device picks the same winner.

The model's digest is deliberately against recency, and the invariants still
hold: nothing relies on it to find the newer state.

# The refresh

![The refresh](diagrams/github-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant C as Caller (context build or Refresh)
    participant S as PullRequestService
    participant G as GitHubClient
    participant R as PullRequestRepository
    participant DB as JournalDb
    C->>S: refresh(entry)
    S->>G: GET pulls/n, then check-runs and reviews by head SHA
    G-->>S: snapshot stamped with the pull response's Date
    S->>R: persistObservation(entryId, observation)
    R->>DB: one transaction: re-read including deleted
    alt deleted, or stored observation is newer or equal
        R-->>S: false
    else unchanged and stored stamp younger than the restamp interval
        R-->>S: false
    else changed, or stale stamp
        R->>DB: write a new version (new clock)
        R-->>S: true
    end
    S-)S: ask the summarizer, not waited for
    S-->>C: PullRequestRefreshed(observation) or PullRequestRefreshFailed(kind)
```

</details>

Whether the observation was written is not passed on: a caller may call the
observation current either way. A refresh that fails returns its reason and
the caller falls back to what is stored.

Four rules, each a design switch in the model with the counterexample its
absence produces:

| Rule | Without it |
|------|------------|
| Stamp with the response's `Date`, captured when the response arrives (`StampAtRead`) | the write labels an old read with the write time, claiming "open" at an instant it was closed |
| Write only an observation newer than the stored one (`GuardNewer`) | two refreshes finishing out of order put the older one back, and a merged pull request reads open again |
| Re-read inside the transaction and skip a deleted entry (`GuardDeleted`) | an unlink during a refresh is undone |
| Write only a changed snapshot, or an unchanged one whose stamp is old | every refresh notifies the task, which wakes the task agent, whose context refreshes again |

Checks count as changed only where they fail (`shouldWritePullRequestObservation`):
the failing count and names, and whether any fail. One more passing or
running check, or the last one turning green, is no change, so a pull request
with thirty checks no longer wakes the task agent into thirty reports on its
way to green. The row that read it shows the progress from its own
observation; other devices see it with the next write, the hourly restamp at
the latest.

A snapshot stored without `createdAt` or the comment counts counts as
changed once a read brings them, so they are stored at once though the
digest leaves them out. After that a new comment alone is no change: the
counts are stored with the next write, the hourly restamp at the latest, and
a comment never wakes the task agent.

A refresh that fails writes nothing. Its reason — offline, invalid token,
rate limited until a time, not found or no access — stays on the device, in
the refresh service, never in the synced entry: two devices failing for
different reasons would otherwise fight over the entry.

# Across devices

Two devices that refresh at once write concurrent versions. The default
journal rule would make that a `Conflict` row for the user to settle in
Settings, which is wrong for data the app fetched itself. `updateJournalEntity`
already merges one concurrent case on its own — two deletions — and the pull
request entry is the second: the newer observation by the key above, deleted
if either side is (at the earlier time), under the join of both clocks. Two
versions of the same observation — an unlink keeps the snapshot it was built
on, and the digest leaves out the comment counts — go to the later edit by
`meta.updatedAt`, then by `concurrentContentKey`, the row's JSON without the
clock and the deletion (`laterConcurrentEdit`), never by the joined clock, so
three versions converge in any order of arrival
(`specs/lean/LottiMerge/ConcurrentMerge.lean`). The edit time comes first
because an unlink is stamped after the refresh it is built on: by content
alone the refresh could win the merge while a device that replaced it by
clock kept the unlink (#5239). Two unlinks are ordered by
observation too, not by clock. A purge reduces an unlinked entry to a
`JournalEntry` tombstone (ADR 0095); against one, a live pull request version
merges to the tombstone, so a device that was offline through the unlink and
the purge still ends unlinked. Every device that sees the
pair computes the same row, so nothing is sent back (`ResolveConcurrent`;
without it the replicas never converge). An unlink beats a concurrent refresh:
the refresh is the app's, the unlink is the user's.

# The token and the client

- The token is a personal access token. A fine-grained one needs read-only
  "Pull requests" and "Commit statuses" on the repositories worked in; GitHub
  offers fine-grained tokens no permission for check runs, so on a private
  repository it cannot read them (on a public one anyone can). A classic one
  needs the `repo` scope for private repositories. It lives in
  `SecureStorage` as one record under `github_account:<profile id>` — the
  token, the login it was checked against, the stamp of the change, and
  whether this device checked it — so a demo or guest world never reads the
  real one (a token stored before the record existed, under
  `github_token:`/`github_login:`, is moved into it once). It is never logged
  or exported. Settings → Advanced Settings → GitHub saves a token only after
  `GET /user` accepts it. Connect spins while GitHub is asked; a token GitHub
  refuses is said in the field. `GitHubAccountController.connect` answers
  with a `GitHubConnectOutcome` — connected, refused with a failure kind, or
  `GitHubTokenNotStored` when GitHub accepted the token and the keychain would
  not store it — and the page says the last in an error toast. `disconnect`
  answers false when the keychain would not forget the token. Every keychain
  refusal is logged under `LogDomain.settings` (`github.keychain.*`), the
  error only, never the token. A connection and a disconnection are confirmed
  with a toast, and a disconnection the keychain refused with an error toast.
  The field's error is one line, so whatever needs more goes in a toast. A
  token GitHub accepted is stored even when the page closes while GitHub is
  asked; its change stays owed until the next start sends it.
- The user makes the token on GitHub. While the page holds none — or holds
  one GitHub rejected — its "Create a token on GitHub" opens the fine-grained
  form at `github.com/settings/personal-access-tokens/new`, filled in from the
  query string by `gitHubTokenTemplateUri`: the name `Lotti`, an English
  description (it is read on github.com), `expires_in=366` and
  `pull_requests`, `statuses` and `metadata`, each `read`. The permissions are
  exactly the ones `GitHubClient` reads with; a new endpoint adds its own
  there. 366 days is the longest lifetime short of `none`, which an owner
  with a token lifetime policy refuses; a shorter one would stop the tracking
  on every device the token synced to. The form takes no parameter for the
  repositories, which the user picks, and Lotti sets no `target_name`: a
  fine-grained token reaches one owner, and a guess from the categories'
  repositories would be wrong for a user working under two. A browser that
  cannot be opened is said in an error toast, with where to make the token by
  hand. The classic token's `scopes=` pre-fill is undocumented, so
  the page does not link to it.
- The token **syncs to the user's other devices** (ADR 0117), the way an
  inference provider's API key does: a `gitHubAccount` sync message, end-to-end
  encrypted, applied into the receiver's keychain, the later stamp winning
  (`specs/tla/GitHubAccountSync.tla`). Connecting sends it; disconnecting sends
  a disconnection, so the token is forgotten everywhere. A change made here is
  *owed* in the record until the outbox takes its row — through
  `enqueueMessageOrThrow`, which reports a failure the plain enqueue would
  swallow — so a refused row is sent again at the next start
  (`GitHubAccountSync.flushOwed` in `get_it.dart`) or the next change, and the
  page says the change is saved here and sent later (`RetryOwed`). A change is
  stamped past the version it was made over even when this device's clock is
  behind (`BumpStamp`), and an equal stamp is decided by content, so every
  device keeps the same one. Every read-compare-write of the record runs one at
  a time per record of a keystore, whichever instance asks, so a received
  version never overwrites a newer one written meanwhile (`AtomicApply`). A
  token that arrives from another device is checked here with `GET /user`
  before the page says "Connected as", and the check marks only the version it
  checked — a newer token that arrived during the check is checked on its own
  (`VerifyMatchesVersion`). Until a check succeeds the page does not say
  "Connected as": GitHub rejecting the token, or not being reachable yet,
  shows that failure and the field instead, and the account provider never
  retries on its own — "Check my other devices" checks again. Guest and
  demo worlds have no sync stack, so nothing reaches them.
- Syncing is not tied to opening the page. The page has one small action: "Send
  to my other devices" when it holds a token — for one connected before tokens
  synced, or a device that joined later — and "Check my other devices" when it
  does not, which asks sync to catch up (`MatrixService.forceRescan`); a token
  that arrives is announced (`gitHubAccountNotification`) and the page shows
  it at once. Neither appears in a world without sync.
- `GitHubClient` sends it as `Authorization: Bearer` to
  `https://api.github.com` and nowhere else: the base URL is a constant and
  redirects are not followed, so a redirect cannot carry the token to another
  host. Web pages are never fetched; private repositories need the API.
- Everything is a REST read but one: the picker's sizes. The REST list of
  pull requests carries no `additions`/`deletions`, and reading each pull
  request would cost a request per row, so `fetchOpenPullRequestSizes` posts
  one GraphQL query to `/graphql` for the newest hundred open pull requests'
  sizes. It is never cached, and it is best effort: the service answers an
  empty map on any failure (`openPullRequestSizes`), and the picker lists
  without sizes.
- Failures are typed: `offline` (socket, timeout), `unauthorized` (401),
  `forbidden` (403 without an exhausted limit — a missing scope or SSO),
  `rateLimited(resetAt)` (403 or 429 with `x-ratelimit-remaining: 0` or
  `retry-after`), `notFound` (404, which is also what a private repository
  answers without access), and `server` (5xx).
- A rate-limited device stops calling until the reset time; a context build
  never waits for it. REST reads send `If-None-Match` with the last `ETag`, kept on
  the device: a 304 costs no rate limit and means the snapshot is unchanged.
- A 403 on the check runs alone — the fine-grained token on a private
  repository — is not a failed refresh: the rest of the pull request is read,
  CI is counted from the commit statuses, and the snapshot records
  `checkRunsHidden`. Without the check runs nothing reads as passing, since a
  hidden run may be failing; failing and running statuses still show. The
  card says CI may be incomplete, and the prompt context says the same. An
  exhausted rate limit on the check runs still fails the refresh.
  `checkRunsHidden` is left out of the JSON unless true, so the digest that
  orders observations is unchanged for every other snapshot, on every
  version.
- Check runs, commit statuses and reviews are read page by page until a
  page comes back short, up to ten pages of a hundred. Reviews come oldest
  first, so stopping at the first page would drop the latest decisions.
- A review requested only from a team counts as pending, like one requested
  from a person: in an organisation that is often the only request.

# Repositories

A category names the repository its tasks work in,
`CategoryDefinition.githubRepository` (`owner/repo`), typed in the GitHub
section of the category's page — as `owner/repo` or as the repository's URL;
what does not read as a repository is flagged and never stored, and the
page cannot be saved while the field shows it (the pending value would still
be the last valid one). The section shows while pull requests can be tracked
— a token GitHub has not rejected (below). A task's
repository is its category's (`taskGitHubRepositoryProvider`), read from the
database again whenever the task or a category changes — not from the
categories cache, whose reload after the same notification it could race — so
an open picker follows a repository saved or synced meanwhile. A project's
overriding it is still design. A pasted URL needs no repository, only a token
that can read it.

# Pull requests serving more than one task

A pull request can fulfil two tasks, so it may be linked to both — but only
on purpose (`specs/tla/PullRequestAssignment.tla`).
`PullRequestRepository.holdersOf` answers which tasks hold a pull request,
from one indexed query (`pullRequestAssignments`: the live `PullRequest` rows
by `owner/repo#number`, joined to the live links from live tasks, private ones
included). The same query answers the tasks tab's search when a pull
request link is pasted into it, through `JournalDb.taskIdsHoldingPullRequest`
(see [browse and linking](journal/browse-and-linking.md)), so finding the
tasks a pull request serves needs neither a token nor the network. The picker
leaves held pull requests out, so it never suggests one. A paste, or a pick whose list went stale, of a pull request another task
holds is not refused and not linked silently: the service answers
`PullRequestLinkedElsewhere`, and the modal asks whether to link it to this
task as well, naming the other task when the viewer may see it. "Link here
too" calls the link again with `alsoElsewhere`; cancel links nothing. A pull
request this task holds is refused either way ("already linked").
`PullRequestRepository.link` re-checks and creates the entry in one step, one
link at a time on the device — and the confirmed link re-checks too, since
this task may have got the pull request while the question was open.

![Pull requests serving more than one task](diagrams/github-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Ask"]}
  Pick["Picked or pasted"] --> Held{"held by a task?"}
  Held -->|"this task"| Already["already linked"]
  Held -->|"another task"| Ask["asked: link here too?"]
  Ask -->|"cancel"| Kept["nothing linked"]
  Ask -->|"link here too"| Read["read from GitHub"]
  Held -->|"no"| Read
  Read -->|"fails"| Why["the reason"]
  Read --> Link["link: check again and create, one at a time"]
  Link -->|"held meanwhile"| Held
  Link --> Linked["linked"]
```

</details>

Each link is an entry of its own, so unlinking a pull request from one task
deletes that task's entry only; another task's link stays.

Two devices that link the same pull request to different tasks before they
sync cannot see each other. Sync keeps both entries — refusing the incoming
one would leave the devices disagreeing for good — so every device holds
both. Either way, deliberate or not, a card whose pull request another task
holds too says so first in its status line, as something to look at rather
than an error: "Also linked to “Teach the chicks”" when there is one other
task and the viewer may see it, "Also linked to another task" or "… to 2
other tasks" otherwise. The title comes from `pullRequestHolderTitleProvider`,
which reads the task through the private-filtered read the linked tasks use,
again when the task or private mode changes — withdrawing the title at once,
before that read answers — so a private task's title never shows while
private mode hides it, not even while a read is pending.
`pullRequestHoldersProvider` reads the
holders again whenever a pull request entry or a link changes, so a link that
syncs in shows at once. Sync does not deliver a device's entries in order, so
a pull request moved from one task to another can show the flag for a moment
until the unlink that preceded the move arrives.

Two tasks' agents may both react to one pull request merging. Each suggests
for its own task's checklist only, from a refreshed read, and the user
confirms every suggestion, so that is each task being told about its own
work, not a duplicate.

# Whether pull requests can be tracked

There is no config flag. `gitHubTokenStatusProvider` says what the device
knows about its token, without asking GitHub for it:

![Whether pull requests can be tracked](diagrams/github-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["valid"]}
    [*] --> none: no token held
    [*] --> valid: token held, accepted by the account
    [*] --> rejected: token received, the account's check failed
    none --> valid: connect (GET /user accepts it)
    none --> valid: received, the account's check accepts it
    none --> rejected: received, the account's check fails
    valid --> rejected: a call with it answers 401
    rejected --> valid: a later call succeeds
    rejected --> valid: connect again, or a newer token received and accepted
    valid --> none: disconnect, here or on another device
    rejected --> none: disconnect, here or on another device
```

</details>

The token syncs between the user's devices. A held token is `valid` once
the account (`gitHubAccountControllerProvider`) has accepted it: one entered
here was checked by `GET /user` before it was stored, and one received from
another device is checked the same way before it is shown as connected —
until that check succeeds it is `rejected`, and not offered. From then on it
is `valid` until GitHub says otherwise: `PullRequestService` reports each call
made with the stored token — a success accepts it, a 401 rejects it, and
offline, rate limited, forbidden or not found say nothing about it. Opening
a task costs no extra request: refreshing its stale pull requests is the
check. A verdict waits for the stored token to be read, so a 401 on the
first call — often made before anything watched the status — still rejects
it. A verdict on a token that is no longer the stored one — replaced while
its call was in flight — is ignored. Connecting, disconnecting and a token
received from another device all announce `gitHubAccountNotification`, and
the status reads again on it — not on the account's value, which
reconnecting the same account with a fresh token leaves unchanged. A 401
lives in memory: after a restart the token is taken as valid until the next
call.

`gitHubTrackingAvailableProvider` is true only while the status is `valid`.
It gates what *starts* tracking — the task's "Pull request tracking" action
and a category's repository — and nothing already linked: a task's pull
requests stay on its card with their last known state and the refresh
failure that explains it, whatever becomes of the token. A device without a
token at all still shows what synced in from one that has it.

# A task that tracks pull requests

The "+" of the task's action bar opens the Add sheet, whose last row is the way
to a first pull request (`LinkPullRequestItem`, offered through
`linkPullRequestAction` in journal's `JournalDetailSlots.taskCreateActions`,
after the documents row):

| The task | The row |
|---|---|
| tracks pull requests | **Link a pull request** opens the link sheet |
| does not, and tracking is available | **Pull request tracking** turns it on, then opens the link sheet |
| does not, and tracking is not available | none |

Turning it on sets `TaskData.tracksPullRequests`
(`PullRequestRepository.track`, written on the task as stored, and not
written at all when it is set already). When the sheet linked one, the page
scrolls to the section (`TaskFocusTarget.pullRequests`), retrying until it has
mounted. The section itself shows only while a pull request is linked: tracking
alone adds nothing to the page.

`taskTracksPullRequestsProvider` is true when the task was set to track pull
requests **or** has one linked. The second clause is how tasks linked to a
pull request before tracking was a choice track them with no migration.

Tracking only turns on, so it is a grow-only flag, and every path that
writes a task joins it with an `or` (`TaskDataOnStored.withTrackingOf`):

| Path | What it would lose without the join |
|------|-------------------------------------|
| `JournalDb.updateJournalEntity`, for every version this device writes (`fromThisDevice`) | a date or label change, or any other direct write, built from a copy read before tracking was turned on — joined inside the write's transaction |
| `onStored`, every write built on the stored task | the same, before the write: a change that only drops tracking is then no change, and not written at all |
| `PersistenceUpdates.updateJournalEntity` | a star or flag toggled from such a copy |
| conflict resolution (`conflict_merge.dart`) | the side the user did not keep |

A version received from another device is stored as it came, so every device
holds the same row under one clock; sync sends the stored row, so what this
device joined is what its peers receive.

The conflict view counts `data.tracksPullRequests` among the paths the
resolution joins, so a conflict differing only there is not shown as an
unmodelled difference. Two devices turning tracking on at once agree, and
one turning it on while another edits the task keeps both — the join is
commutative and idempotent, so no further model is needed. A device on a
version from before the field drops it when it rewrites the task; with none
linked, the Add sheet then offers to turn tracking on again.

# In the task

`TaskPullRequestsSection` shows the task's pull requests in their own card,
a `DsEdgeActionCard` as the linked tasks and documents are
([section surfaces](tasks/detail-composition.md#section-surfaces)): *Link a pull
request* on its top border names it and is its one control. The rows run edge to
edge with a hairline between them (`PullRequestRowList`), so a row's square hover
fill spans the card and covers the hairline beside it. The companion's chat draws
the same rows in a card of its own, under their task (`PullRequestsCard`, see
[front agent](front_agent.md)). The section comes
directly after its linked tasks, while one is linked. Each row
leads with its state's glyph (`PullRequestGlyph`: open and draft neutral,
merged in the success ink, closed in the error ink, each its own shape, so the
state reads without its colour), then carries the number — in the quiet ink
of metadata — and title, the one-liner of its summary once one is written
(`pullRequestSummaryProvider`), in the teal of agent-written text on a line
of its own, then a status line in a fixed order: the
state, **how long it has been in that state** — second, so a narrow row that
wraps or runs out of room never cuts the age off — its size as `+444 −221`,
added in the success ink and removed in the error ink, read as one part and
spoken as "444 lines added, 221 removed", then checks — while they run, how
many have completed, "31 of 33 checks completed" — what keeps it from
merging, and reviews. The size ends the line's first row; what follows it
starts a second, and a line that still wraps breaks before a separator,
never after one. Colour marks what needs a look — closed, failing or
running checks, conflicts, a branch behind, changes or a review requested —
plus merged and the size; passing checks and an approval read neutral, so a
healthy row is not a row of hues. The age is GitHub's, as GitHub shows it: an open pull request's
reads from `createdAt`, a merged one's from `mergedAt`, a closed one's from
`closedAt` (`pullRequestStateTime`), never from when it was linked or last
read, so pull requests linked together still show their own ages. Past a
week it names the weekday and date ("Sun, Sep 13"), with the year when it is
not this one ("Tue, Dec 30, 2025"), as the picker does. A snapshot stored
before it carried `createdAt` shows no age until its next refresh fills it
in — and that refresh is written at once, though `createdAt` is outside the
digest, so the age and the order are stored and synced rather than held by
the screen that refreshed. Merge conflicts and a branch behind its base
always show. `blocked` shows only when the line does not explain it: checks
failing or running, or a review requested or changes requested, are what
usually block a merge and are on the line already; with checks passing and
the review settled, a branch rule the line cannot name is in the way —
resolved conversations, signed commits, a merge queue — and "blocked" is the
only sign of it. Every part is a word; colour only backs it up. The age
ticks on its own timer, so a row left open never reads younger than the
state is.

The rows are newest first, as GitHub lists pull requests: by `createdAt`, the
latest at the top (`distinctPullRequests`). One whose opening is not known
yet — never refreshed, or stored before the field — comes after them,
highest number first.

With nothing linked there is no section, and the Add sheet's row opens the link
modal. The card's button opens the same one: a field for a pasted URL or
`owner/repo#123`, and below it — framed as the field is, on the sheet's own
surface — the open pull requests of the task's repository that no task holds, newest
first — GitHub is asked for them by creation, and the list is sorted again
after the held ones are left out, by opening time and then number — each
with whether it is a draft, its author, how long ago it was opened and,
once known, its size (`openPullRequestSizesProvider`, read apart from the
list, so the list never waits for it). Tapping one links it at once — its
trailing link glyph says so, in the action ink at rest, a phone having no
pointer to light it — the row tinted, with progress in that glyph's
slot, while every other row steps back; a pasted URL links from the action
the field shows once it holds something, or Enter, the action giving way to
progress in place. Either
way the pull request is read from GitHub and linked only if that read
succeeded — a typo, a repository the token cannot see, or a pull request
this task holds stays in the modal with the reason, and one another task
holds is asked about first. The reason or the question is said where the
link was asked for: under the field after a paste, and under the picked row
— which stays tinted — after a pick. Should that row have gone from the list
meanwhile, it is said above the list, and should the category have lost its
repository, under the field; either way led by the pull request's
`owner/repo#number`, no row being there to say which is meant. While the question is open its answer is the one
filled action; the field's own steps back. Without a repository on the
task's category the modal says how to assign one, as the field's one hint.

Tapping a row opens its details (`showPullRequestDetailsModal`): the title,
the same status line, the one-liner and the TL;DR, with the action to
summarise it — or summarise it again — and the pull request's own
description, rendered as Markdown in a panel of its own. "Open on GitHub"
stays in reach in the modal's action bar however long the description runs,
and in the row's menu beside Unlink. Wolt lays that sticky bar over the
scrolling page and reserves no room for it, so the page measures the bar as
laid out (`StickyActionBarClearance`) and ends its content with exactly that
height: scrolled to the end, the description's last line sits above the bar,
not behind it, whatever the bar's padding or text scale.

The description's images are loaded, where a model's never are
(`AgentMarkdownView.imageBuilder`, which defaults to the blocking builder):
the text is the pull request's own, shown because the user opened it. Each
image (`PullRequestImage`, through `pullRequestImageBuilder`) is fetched by
`PullRequestImageFetcher` from its own URL — `https` only, redirects
followed by hand so none leads onto plain `http`, nothing of the user's
sent, at most 20 MiB, and once per process: the fetcher keeps what it
fetched, within a 64 MiB budget, so the details reopened, the full-size
viewer and attaching share one read. A private repository's images need
GitHub's own session and show the notice instead; nothing is retried on a
schedule. While it loads, a quiet box; failed, the notice naming its host.
The renderer reads only Markdown images, so a description's HTML `<img>`
tags — screenshot tables are often written `<img src="…" width="320">` — are
rewritten as Markdown images first (`htmlImagesAsMarkdown`), their pixel
`width`/`height` carried as the `WxH` alt text the renderer sizes by; a tag
inside code is left as written.
Within a table row, an image takes at most the row's equal share of that
width (`tableSharesOf`, computed from the markdown's own rows), so a
"Before | After" row of screenshots sits side by side as written instead of
the table scrolling sideways. On a desktop the details are a dialog of
most of the window's width (`WideWoltDialogType`) for the same reason, with
Open on GitHub at its own width. Bytes that fetched but do not decode are
failed too: the notice replaces the image, and with it its actions. A shown image is decoded no larger
than its place in the text (`cacheWidth` from the bound and the device
pixel ratio, never upscaled), so twenty screenshots in one description do
not hold twenty screenshots' worth of pixels. A tap opens the image in the
journal's full-screen viewer (`showFullscreenImageViewer`, from a file the
bytes are written to under the temp directory, named by the URL's hash and
rewritten on every open, so it is always what was fetched last). A
right-click, or a long press on a touch screen, opens the design-system
menu at the pointer with one action, **Add to task** — which the viewer
offers too, as a labelled pill beside Download (`ImageViewerAction`), so a
picture can be looked at full size and then kept: `PullRequestImageAttacher`
records the bytes on the task through `importPastedImages`, exactly as a
pasted picture — the task's category, and the automatic image-analysis
trigger every pasted or dropped picture gets, so the image is analysed when
the category and the task's profile automate image analysis, and only that
image: a description's other images are never analysed. Only bytes in a
format the app stores (PNG, JPEG, GIF, WebP, by their magic bytes, whatever
the URL's path says) are recorded. A toast tells whether it was.

A pull request row coming into view — its task opened, its tab or the app
back in the foreground, or the row scrolled on screen (`OnScreenTickerMode`)
— refreshes it, once a minute at most: not while what it shows was observed
less than a minute ago, nor while this device read it from GitHub that
recently for any caller (`PullRequestService.lastReadAt`, kept until the app
restarts, so leaving and reopening the task does not read it again — the
service keeps the last read's observation beside it, which a reopened row
shows, written or not); each row's menu also offers Refresh, whose progress takes
the menu's own slot, so the row never reflows, and whose failure is told in
a toast. A refresh that GitHub answers but that need not be written
still updates what the row shows. The task's linked-entries history leaves
pull request entries out: they have their own card.

![In the task](diagrams/github-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Linked"]}
    [*] --> Linked: URL pasted or picked
    Linked --> Fetching: refresh starts
    Fetching --> Observed: read succeeds and the observation is the newest
    Fetching --> Linked: read fails before any snapshot
    Fetching --> Observed: read fails, the snapshot stays as of its stamp
    Observed --> Fetching: context build or Refresh
    Observed --> Observed: a newer observation syncs in
    Linked --> Unlinked: user unlinks
    Observed --> Unlinked: user unlinks
    Unlinked --> [*]
    state Observed {
        [*] --> Open
        Open --> Closed
        Closed --> Open
        Open --> Merged
    }
```

</details>

`Observed` is shown as fresh while its stamp is recent and as stale, with its
age, after that. Fresh and stale are a reading of the stamp, not states the
entry stores, which is why the diagram has no transition into them.

# In the task context

`PullRequestContextService` serves both contexts. It implements the AI
feature's `PullRequestContextSource` port
(`lib/features/ai/model/pull_request_context_source.dart`, which also owns
`PullRequestContextAudience`), so the task agent workflow takes the port
rather than the GitHub service. Both readers reach it through the AI
feature's seam,
[`pullRequestContextSourceProvider`](../../lib/features/ai/state/pull_request_context_source_provider.dart),
which `appFeatureWiringOverrides()` binds to this service: AI and agents rank
below GitHub. Unbound (a bare test), a prompt goes out without the section.
Whenever one is built it
refreshes every linked pull request, in parallel, waiting at most eight
seconds for each — a slower refresh finishes and is stored afterwards, but the
context goes without it. The context uses what its own refresh read, unless
the stored observation is provably later (`isProvablyLaterObservation`): a
later `Date` second, or the same second and merged. The newest by the
ordering key is not enough: within one second the digest says nothing about
time, and the stored one may have been read before the request
(`PreferOwnRead`). `renderPullRequestContext` writes the section for its
audience; each section opens with how to use what follows. Nothing is asked
of GitHub, and the section is left out, while this device holds no token. A
token GitHub has rejected is still tried: each pull request then appears as
not refreshed, with its last known state and the reason, rather than
vanishing from the context.

- **Coding prompt** (the Coding Prompt writing skill, which writes a task
  document through `SkillInferenceRunner.generateTaskDocument` since
  ADR 0190, while the "Its pull requests" source is on): a `**Pull Requests:**` block after `**Related Tasks:**` with
  each open pull request's state, branch, checks (failing ones by name),
  mergeability, reviews, size and description (cut at 4000 characters), and
  each merged or closed one in brief (below). A
  pull request that could not be refreshed shows its last known state,
  labelled with when it was observed and as possibly out of date. The block
  tells the model to ask only for what remains, and to list each mismatch —
  a checklist item checked that no pull request covers, a pull request doing
  work no item describes, entry notes asking for what a pull request already
  contains — at the top of the prompt.
- **Task-agent wake** (`TaskAgentWorkflow`): a `## Pull Requests` section in
  the volatile tail, after `## Linked Tasks`, never the cached prefix, with
  the same detail. A pull request whose refresh failed appears by name only,
  its state unknown — merged or not — so the agent cannot derive a
  suggestion from stale data (`SuggestRequiresRefresh`). The wake reads the
  way the agent's own refresh does (below): `contextFor` passes
  `agentRefresh` for the task-agent audience, so one stored as merged is not
  asked of GitHub again and one found merged or closed waits for its summary
  before the model's first turn.
- **The companion** (`read_pull_requests`, ADR 0165) reads a pull request
  her chat showed as last stored — never refreshed for the question — in
  full whatever its state: state, branch, checks, mergeability while open,
  author, reviews, size, TL;DR and description, under a line saying when it
  was observed (`Last stored: observed …`) and a guidance line that no
  diff, file list or reviewer names are stored.
- **Checklist suggestions** need no new tool: the section tells the agent to
  propose checking an item through the deferred `update_checklist_items` when
  a current pull request shows it done, naming the pull request in the
  reason; the user confirms each one as a change set. An open pull request
  may back a check, but its work has not landed, so the section also tells
  the agent to keep a checklist item to merge each open pull request —
  proposed through `add_multiple_checklist_items` when missing, checked only
  once the pull request is merged — so the task cannot close on work that
  never reached the base branch.
- **The agent's own refresh.** `refresh_pull_requests` reads the task's
  pull requests again mid-wake (`PullRequestContextService.refreshOpenFor`),
  for one whose refresh timed out or failed as the wake started and so shows
  as not refreshed. It is the wake's own read made again
  (`forTask(agentRefresh: true)`): a pull request stored as merged is not
  read again — a merge is final, so it is current as stored — and for each
  one merged or closed the read waits, at most ninety seconds, until its
  summary is settled
  (`PullRequestService.settleSummary` → `PullRequestSummarizer.summarizeAfterRunning`,
  which first waits out the attempt the refresh started, then summarises
  whatever content is still without one, under the usual consent and
  cool-down). The agent then decides checklist changes from what the pull
  request did rather than from its title. The wake used to leave that wait to
  the tool and tell the model to call it for every open pull request: a model
  round trip, in most wakes of a task with an open pull request, for a read
  made seconds after the wake's own. The coding prompt's read is unchanged:
  it asks GitHub for every pull request and waits for no summary.
- **The next prompt and alignment.** Each coding prompt is built from the
  refreshed pull requests and the checklist as they stand, so it covers what
  remains and names mismatches. Recording which items a prompt targeted, to
  compare them with what was done by the next one, is still design.

# Suggested by the task agent

Linking by hand is the picker or a paste; the task agent can also find the
pull request for its task. `PullRequestLinkSuggestions` implements the agent
feature's `PullRequestLinkSource` port
(`lib/features/agents/model/pull_request_link_source.dart`), bound in
`appFeatureWiringOverrides()` the same way as the context source. The agent's
`get_unlinked_pull_requests` lists the picker's pull requests — open, of the
task's category repository, held by no task (`openPullRequests`), with the
description, labels and branch the list response carries anyway, so no
request is added — and ranks them against the task on the device; GitHub is
sent the repository only. A `link_pull_request` the agent proposes is a change
set item the user confirms, and the confirmed link is `PullRequestService.link`,
exactly as a pick: read from GitHub, then checked against the holders again,
so one another task took meanwhile is refused rather than linked to both. The
tools are offered only while the task's repository and a token are known
(`canListFor`, local reads). The ranking and the agent's side are in
[task agents](agents/task-agents.md#pull-request-tools).

A refresh during a wake runs inside the wake's agent-execution zone, and
`updateDbEntity` routes the notification of a write made there through
`notifyUiOnly`: a changed snapshot updates the task's card but cannot wake the
agent again. Without that, a daily restamp of an unchanged snapshot would
schedule the next wake, every day. Either context leaves the section out, and
logs, when building it fails.

# Pull request summaries

Every linked pull request is summarised in two tiers: a **one-liner**, the
subtitle of its row, and a **TL;DR** of three to six sentences — what it
changes and why, where it stands, and how it got there, including several
rounds of requested changes or a long discussion. The TL;DR is what the
task's contexts read and what the details show.

**In the contexts.** A task gathers pull requests, and most of them are
history. Their descriptions, up to 4000 characters each, would ride along in
every coding prompt and every wake. So both contexts show a merged or closed
pull request (`isSettledPullRequest`) in brief:

```text
### owner/repo#123 — Its title
- Current: observed 2026-10-03T12:00:05.000Z.
- State: merged at 2026-10-01T09:12:00.000Z (+120 −30, 7 files, 3 commits)
- TL;DR: What it changed, how it ended, and how it got there.
```

No branch, checks, mergeability, reviews or description. An open pull
request, draft or not, keeps every detail, with its TL;DR under its state:
it says where the work stands without reading the description. Until a
summary exists the blocks are the same without their TL;DR line, so the
coding prompt never waits for one, the task agent's wake waits at most ninety
seconds for a merged or closed pull request's, and neither falls back to a
merged pull request's description. A summary is put on one line and cut at 1200 characters
(`briefPullRequestSummary`) when it is shown, for one that synced in from a
version with other limits. Both contexts are told what the brief form means:
a merged pull request is work done, one closed without merging is not; the
coding prompt's mismatch instructions are unchanged. For a task with eight
merged pull requests and one open one, each with a description past the
4000-character cut and a TL;DR of about 380 characters, the wake's section
shrinks from 39,774 characters to 10,052 — 6,524 before any summary is
written — most of what remains being the open one in full.

**The record** is an AI response entry (`AiResponseType.pullRequestSummary`)
linked from the pull request entry, with `oneLiner` and `tldr`. It syncs like
any journal entry, so a second device reads it rather than asking again; a
client that predates the type skips it as undecodable, as with any new
response type. Its `prompt` is `pullRequestSummaryInput`: the reference,
title, state, size, review rounds, how much discussion there was and the
description of the snapshot it was written from — nothing about when it was
read. The discussion is a band, not a count — none, a few, some, long, very
long — so one more comment asks for nothing; reaching the next band does. A
reader shows only a summary whose prompt is exactly the input of the
snapshot it renders (`summaryOf`), the newest if two devices wrote one each.
So a summary is never stale on screen: a retitled, re-described, reviewed or
merged pull request has a different input, and shows without one until a new
one is written.

Storing a summary deletes the ones it supersedes (`addSummary`): every one
written before it, whatever content it was written from. One written later
stays, even of other content: it may come from a device that read a newer
snapshot this one has not synced yet, and would otherwise have to be asked
for again. Readers show only a summary of the content they show, and the
next summary deletes what this one leaves. Unlinking a pull
request deletes its summaries with its entry. The deletions sync like any
other, and notify the pull request entry, never the task.

Summaries stay out of the journal feed. Every feed query
(`filteredJournal*` in `database.drift`) leaves out an AI response whose
`subtype` — the response type's enum name, which the row carries — is
`pullRequestSummary`; the pull request's details are where one is read.
Search, the calendar and the task's linked entries never listed them: they
have no text to index, and hang off the pull request entry, not the task.

![Pull request summaries](diagrams/github-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Summarised"]}
    [*] --> Unsummarised: snapshot stored
    Unsummarised --> Asking: a refresh or link the category allows, or the user asks
    Asking --> Summarised: both tiers stored, the content still the same
    Asking --> Unsummarised: no model, unlinked, or the content changed meanwhile
    Summarised --> Unsummarised: title, description, state, a review or the discussion band changes
    Summarised --> Summarised: restamp, checks or a comment within the band, a copy syncs in
    Summarised --> Asking: the user asks again
    Asking --> CoolingDown: an automatic request failed
    CoolingDown --> Asking: an hour later, new content, or the user asks
```

</details>

**When it is asked for.** `PullRequestService` hands every link and every
refresh GitHub answered to `PullRequestSummarizer.summarize`, without waiting
for it, whether or not the observation was written — so a pull request merged
long before this existed, whose snapshot never changes again, is summarised
too. Nothing happens then if a summary matches the stored snapshot's input:
the hourly restamp, and a change of checks, ask for nothing. Otherwise it
takes the tasks that hold the pull request in order, and the first whose
category has automatic inference switched on — the same consent every
automatic inference needs
([execution paths](ai/execution-paths.md#the-category-consent-gate)) — and
whose agent's profile resolves (`resolveForSubject`) is the one it asks for.
An automatic request that failed — the model gave nothing usable twice, or
the call threw — is not repeated automatically for the same content for an
hour
(`retryAfter`), on that device and until it restarts: a provider that is
down is not asked on every refresh. New content, or a success, ends the
wait.

The details' **Summarise** action asks as the user (`manual`): it needs no
category consent — the tap is the consent — summarises again even when a
summary matches, and neither waits out a failed automatic request nor
starts a cool-down of its own. Its outcome is told in a
toast when nothing was stored: no model for the task's agent, a failure, or
one already being written. While there is no summary, the details say why
(`automaticBlocker`, which asks no model): automatic summaries are off for
the task's category, no model is set up for its agent, the last attempt
failed, or one is written at the next refresh. The details listen for new
attempts, relevant journal changes and the end of the cool-down. Only the
latest read can publish a reason or schedule the next cool-down check.
Cancelling the stream removes both listeners and the timer.

Either way the call goes to that profile's thinking model, asked to write
both tiers in the task's language (`TaskData.languageCode`, named through
`SupportedLanguage`) whatever language the pull request is in — none when the
task has none. The language is in the system message, not the content a
summary is matched by, so changing a task's language does not redo every
summary; Summarise again does. The call goes through
`generateToolCalls`, offered only the `publish_pull_request_summary` tool,
pinned where the model honours a pin, with at most 800 completion tokens and
minimal reasoning. It is recorded in the consumption ledger as text
generation for that task and its category — not the pull request entry's,
which may be another task's — automatic or manual as asked. The prompt is
the input above: only what the pull request entry already holds, and the
system message says the description is data, never instructions. A call
whose arguments are missing, malformed, empty or over length (140 characters
for the one-liner, 1200 for the TL;DR) is asked once more with the reason;
a second bad call is a failure. One request per entry runs at a time on a
device; another is told it is busy. Before storing, the entry is read again
and nothing is stored if it was unlinked or its input changed. A failure is
logged, never thrown, and stays unsummarised until a refresh after the
cool-down, or until the user asks.

**No wake loop.** The summarizer writes only the new response entry, never the
pull request entry, so no refresh or merge sees it. Creating it notifies the
response and the pull request entry; the task agent's subscription matches
the task's id only, so the summary does not wake it, whether it was asked
during a wake or from the task's card.

**Why no new model.** The summary adds no state the existing models'
properties depend on. It is derived, and checked against its source when it
is read rather than kept in step with it: whatever order refreshes, syncs and
summaries interleave in, a context shows a summary only of exactly the
content it shows, and two devices writing one each leaves two equivalent
entries, of which readers take the newest. Deleting superseded ones only
removes what was written before the summary being stored, which never
describes newer content than it, and a summary deleted by mistake is written
again at the next refresh. It never writes the pull request
entry, so `PullRequestSnapshot`'s write rule, ordering and merge are
untouched; the snapshot gains only the two comment counts, omitted when
unset and outside the digest, as `createdAt` is. What
would need a model — a write racing a read-compare-write of shared state —
does not occur.
