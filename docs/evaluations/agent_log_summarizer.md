# Agent log summary over a long-running log

`AgentLogLlmSummarizer` folds the oldest part of a task, project or day
agent's log into one running summary (ADR 0017). The folded entries are not
read again, so what a fold drops is gone from the agent's view. This asks
whether a decision made early still stands in the summary many folds later.

## The check

`test/features/agents/service/agent_log_summarizer_eval_live_test.dart`
drives the real summarizer through twelve folds of about ten thousand tokens
of ordinary project entries. Each fold carries ten decisions, every one with a
word found nowhere else in the log; after every fold it counts how many of
each earlier fold's decisions the summary still names. A fold the summarizer
refuses is handled as production handles it: nothing is stored, and its
entries wait for the next fold.

```sh
AGENT_SUMMARY_EVAL_API_KEY=... scripts/agent_log_summary_eval.sh glm-5.3
AGENT_SUMMARY_EVAL_API_KEY=... scripts/agent_log_summary_eval.sh mistral-large-4-0 mistral
```

Ten decisions a fold is a busy log. A quieter one reaches every point below
later, not never.

## 2026-11-29 — at a completion cap of 2,048 every model lost history

`glm-5.3` and `deepseek-v4.1-flash-1017` on Melious, `mistral-large-4-0` on
Mistral. Before ADR 0172, with the summarizer as it shipped:

| Model | What happened | When |
| --- | --- | --- |
| Mistral Large 4 | The fold returned no text, so nothing was compacted | the second fold, 2 runs of 2 |
| DeepSeek Flash v4.1 | The summary collapsed — 355 words to 129, losing 38 of 40 decisions; in another run to 9 words, losing all 80 — or returned no text | folds 2 to 8, 2 runs of 2 |
| glm-5.3 | The summary grew about 100 words a fold to 1,067, then was stored cut at the cap; the end went first, so the newest folds were the ones lost | from the tenth fold |

One cause. The cap is on the whole completion, and a model that reasons
before it answers is charged for the reasoning; the summary has no bound of
its own and grows with the log; and a completion the provider cut at the cap
was stored as the summary. On `glm-5.3` after twelve folds the summary held
the first seven folds whole and nothing of the last four.

## 2026-11-29 — with ADR 0172

The cap is 8,000, a completion cut at it is refused, and so is a summary that
comes back at under half of what it was given.

| Model | Decisions kept after 12 folds | Folds refused | Summary |
| --- | ---: | ---: | ---: |
| glm-5.3 | 120 of 120 | 0 | 1,324 words |
| DeepSeek Flash v4.1, run 1 | 120 of 120 | 0 | 1,005 words |
| DeepSeek Flash v4.1, run 2 | 120 of 120 | 1 (no text; taken by the next fold) | 879 words |
| Mistral Large 4 | 120 of 120 | 0 | 786 words |

The guards, with the cap put back to 2,048:

| Model | What happened |
| --- | --- |
| glm-5.3 | Folds 10 to 12 refused as cut off; the summary stayed whole at the nine folds it held, where before it was overwritten |
| Mistral Large 4 | The fourth fold refused as cut off |

So both providers report the cut, and a refusal leaves the summary as it was.
Gemini and Ollama were not run. Their adapters dropped the reason a
completion stopped; they now report a cut the same way, held by unit tests on
each adapter, not by a live run.

## What this does not settle

- **The summary still grows with the log.** 56 to 97 words a fold here, and
  nothing bounds it. At 8,000 tokens a log this busy reaches the cap after
  some fifty folds; from then on every fold is refused and nothing more is
  compacted. That is visible rather than silent, and it is not a fix. A
  bounded summary — frozen pieces, an index, and recall for the rest, as the
  goal agents' digests have — is the work this leaves.
- One sample a cell, two for DeepSeek. The 2,048 failures repeated in every
  run; their exact fold did not.
- No model was run past twelve folds.
- The words that mark a decision are rare ones. A summary that kept a
  decision but renamed its material would count as having lost it; none
  did.
