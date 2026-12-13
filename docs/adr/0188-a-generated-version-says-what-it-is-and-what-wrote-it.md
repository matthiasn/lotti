# ADR 0188: A Generated Version Says What It Is and What Wrote It

- Status: Proposed
- Date: 2026-12-13
- Concepts: [task documents](../../knowledge/features/documents.md), [agent UI surfaces](../../knowledge/features/agents/ui-surfaces.md), [AI execution paths](../../knowledge/features/ai/execution-paths.md)

## Context

A version a writing skill drafted records the skill's id and a summary of
the whole text ([ADR 0185](0185-a-coding-prompt-document-is-written-by-its-skill.md)).
That leaves three questions open. The task's Documents card can only say
when a version was written, not what the document is. The user can edit a
skill ([ADR 0186](0186-writing-skills-are-a-library-the-agent-chooses-from.md)),
so the id alone does not say which instructions wrote a version. And a
proposed document's review card ([ADR 0187](0187-a-proposed-document-is-generated-on-its-card.md))
showed what the text is written from but did not let the user change it, or
say whether the task leaves the device.

## Decision

1. **A one-liner beside the summary.** The output format the runner appends
   to every writing skill asks for a `## One-liner` section before the
   summary. The version stores it as `oneLiner`, and the Documents card's row
   shows it in place of the version's age. A response without one stores
   none.
2. **The skill's revision.** A version a skill wrote stores `skillRevision`,
   a 12-character digest of the skill's instructions as they were when it
   wrote, so a version written before an edit can be told from one written
   after. The digest covers only the instructions: renaming a skill or
   changing its model leaves it unchanged.
3. **The sources it read.** A version a skill wrote stores `sources`: the
   names of what the call read besides the task and its log (linked tasks,
   category knowledge, pull requests). A source that held nothing is not
   named. An unknown name is skipped on reading, so a newer client's version
   still reads.
4. **None of the three is carried.** Like the summary, they describe the text
   a skill wrote. A version written over it, whether by hand or by the agent,
   stores none of them; only the `skillId` is carried.
5. **The review card's sources are the user's.** Each source the skill can
   read is a checkbox on the card, on by default. Generate claims the ones
   left on as the item's `sources` argument (`confirmTimeChoices`), and the
   writing call reads only those. A card with every box on claims no
   argument, and the call reads everything, as before. A saved draft shows
   its sources locked, like its skill and model.
6. **The card says where the model runs.** Under the model, a line names the
   provider and whether it runs on this device or the task is sent to it.
   That is decided by the endpoint the call goes to: the embedded runtime or
   a loopback address is this device. Whether the provider needs an API key
   is not the test, since an Ollama can run on another machine.
7. **Copy once written.** A successful Generate ends with a toast whose
   action copies the written document's text.

## Consequences

- Older versions and saved drafts read without the new fields. Nothing is
  backfilled.
- The row has one line under the title. Where it shows the one-liner, it no
  longer says the agent wrote the version; the document page and its
  History still do.
- The one-liner relies on the model following the format. A model that
  leaves it out still yields a document; the row falls back to its age.
- Switching every box off leaves the task and its log, which every writing
  call reads.
- Proposals across wakes are already matched by their visible summary
  (`Write document "<title>"`), so a reworded request for the same title is
  not shown twice. A different title for the same document still is.
