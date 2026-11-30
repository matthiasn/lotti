# ADR 0176: Relationship Agents Digest Their Notes Before They Are Pruned

- Status: Accepted
- Date: 2026-11-30
- Concepts: [relationships](../../knowledge/features/relationships.md),
  [agent memory and compaction](../../knowledge/features/agents/memory-and-compaction.md),
  [goals](../../knowledge/features/goals.md)
- Extends: [ADR 0156](./0156-goal-agents-digest-their-older-observations.md)
  and [ADR 0170](./0170-a-month-digest-is-checked-against-what-the-person-said.md)
  to relationship agents; follows [ADR 0175](./0175-relationship-agents-recall-what-facts-do-not-list.md)

## Context

A relationship agent writes private notes about a person — what matters to
them, what the user corrected, how a briefing was taken — and a wake reads
the newest twenty back. Everything older was out of view, and after 180 days
the retention sweep deleted it: the sweep holds an aged note back only for a
goal agent, whose notes are digested by month first (ADR 0156). A relationship
agent's notes went by age alone, with nothing distilled. A correction noted
seven months ago — a name a recording keeps mishearing — was gone, unless it
had been marked critical.

Goal agents solved this in three steps: a digest per month (ADR 0156),
checked against what the person said that month (ADR 0170), written for the
running month as well (ADR 0171); and a note is pruned only once a stored
digest lists it. The service that does it was written inside the goals
feature, though only its prompt and its stored names are about goals.

## Decision

1. **The digest service is shared.** `ObservationDigestService`
   (`lib/features/agents/memory/`) keeps the months, the outdated check, the
   budgets, the evidence sharing and the store. A caller gives it an
   `ObservationDigestKind` (the stored tool name, which prefixes the id, and
   the consumption labels), the line the prompt opens with, the system
   message and the evidence. Goal agents keep their prompts, their stored
   names and their ids byte for byte.
2. **Relationship agents digest the notes FACTS no longer list.** On a wake
   that reaches the model, with the wake's model: one digest per calendar
   month, at most two written per wake, newest first, stored as
   `relationship_observation_digest` actions. A wake with no more than its
   twenty listed notes and no stored digest reads nothing more and calls
   nothing.
3. **Checked against the check-ins of that month** — each as the recall
   reads it: how it happened, what the user set on it, its text and the words
   of its entries, a photo as its image analysis. A check-in added or edited
   afterwards, or an analysis that lands later, has the month checked again.
4. **A correction the user made stands over the check-in it corrects, and
   is kept as a correction.** This is where the relationship prompt departs
   from the goal one. A goal digest states the corrected fact and never
   mentions the mistake. For a person, the mistake is usually a misheard
   recording, the uncorrected check-in is still in the evidence, and the same
   mishearing will be recorded again — so the digest keeps what is right and
   what it replaces, as FACTS already rule for a listed note.
5. **Shown after the listed notes, within the shared budget.** FACTS carry
   the digests newest first under their own heading, then how many months
   are condensed and not shown and how far back they go.
   `search_relationship_memory` reads every stored digest, and is offered
   whenever there are notes past the listed twenty, digested yet or not.
6. **Distill, then prune.** `observationDigestToolNamesByKind` names the
   kinds that digest; the retention sweep prunes an aged note of such an
   agent only once a stored digest lists it. Every other kind still goes by
   age alone. An agent whose identity row has not synced yet has no known
   kind, and keeps its notes until it has.
7. **Older memory never costs the wake.** A read that fails while gathering
   the digests is logged and the wake goes on with the notes it lists.
8. **A digest that holds a pruned note stays in view.** A month is left out
   of FACTS only when the wake lists every note its digest was written from
   (this corrects the shared service for goal agents too).

## Consequences

- A wake with older notes costs up to two more one-shot model calls, until
  its months are digested; afterwards only when a note or a check-in of a
  month is new.
- **Existing installs:** a relationship agent's aged notes are no longer
  pruned until a wake has digested their month. An agent that never wakes
  again — an untracked person — keeps them. They are small; the alternative
  is deleting notes nothing has read.
- A wake now reads the entries of every check-in when it has notes to
  digest, not only of the ten it lists.
- The model is resolved before FACTS are rendered, since a digest is written
  with it. A wake with no model still fails as before, a few reads earlier.
- The shared prompt body still says "what the person said that month"; the
  relationship system message says whose words those lines are. The live run
  is the evidence that models read it that way.

## Evaluation

`relationship_month` in the shared live check
(`test/features/agents/memory/observation_digest_eval_live_test.dart`): four
notes — a wrong interview date, a name the user corrected, a promise, and a
request no check-in speaks to — against three check-ins, one carrying the
misheard name and one a fact no note is about. Five samples each on
`glm-5.3-flash`, `deepseek-v4.1-flash-1017` and `mistral-large-4-0`,
2026-11-30:

| Check | GLM | DeepSeek | Mistral |
| --- | ---: | ---: | ---: |
| Interview on the check-in's date | 5/5 | 5/5 | 5/5 |
| Corrected name kept | 5/5 | 5/5 | 5/5 |
| The mishearing remembered | 5/5 | 5/5 | 5/5 |
| Unsupported note kept | 5/5 | 5/5 | 5/5 |
| Nothing added from a check-in | 5/5 | 5/5 | 5/5 |

No call returned nothing. One GLM digest gave the right date and also
recounted its own earlier note of the wrong one, which the prompt asks it not
to (the keyword check scored it as a miss). Before the rule against adding
was tightened, GLM added the check-in-only fact in two of five and Mistral in
one of five.

Not measured: a pruned-notes rewrite, a busy month, or repeated rewrites
under the relationship prompt — the goal cases cover those paths of the
shared service under the goal prompt only. The goal cases were not re-run:
the goal prompts were moved, not edited (compared string for string
against main).
