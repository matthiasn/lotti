# ADR 0199: A Goal Wake Makes the Calls Its Reply Announces

- Status: Proposed
- Date: 2026-12-18
- Concepts: [Goal agents](../../knowledge/features/goals.md)
- Follows: the recall turn of [ADR 0057](./0057-decade-scale-agent-memory.md)
  decision 1, as relationship agents keep it in
  [ADR 0175](./0175-relationship-agents-recall-what-facts-do-not-list.md)
  decision 4

## Context

A goal agent's Phase B wake is one response. After its tool calls,
`GoalAgentStrategy.getContinuationPrompt` sends no further turn: a wake with
nothing material to do must be allowed to do nothing (policy row P2), and a
prompt that asked for more would train churn back in. The one exception was a
batch that searched memory, which gets one turn to read what it recalled.

The rule lived only in code, and the system prompt did not state it. On
2026-12-18 Mistral 5 Flash and Nano
([evaluation](../evaluations/2026-12-18_mistral_5_nano_flash.md)) announced
several actions in their reply, made only the first call and lost the rest.
Their `goals` pass counts were 67 and 62 of 102, against DeepSeek V4.1 Flash's
88. Stating the rule in the prompt raised them to 92–96 and 91.

One failure stayed: a reply telling the user "I'm proposing that change", "I'll
remember that" or "I've noted that" with no call beside it. The user believes
something happened that did not. Wording reduced it but could not remove it.
The words cannot be checked as text: the reply is in the user's language, and
a pattern written in English would miss every other.

## Decision

1. **The reply says what it announces.** `reply_to_user` takes an optional
   `announcedActions`: the goal-agent write tools whose effect the message
   tells the user about, whether done, under way or promised. It is data, as
   `userAskedForBanner` already is, so the check is the same in every
   language.
2. **One more turn, only when something is missing.** If the reply announced
   a tool the wake has not made, the strategy's continuation prompt names the
   missing calls and asks for them, once a wake. A call that was rejected, or
   answered without effect (a fact that could not be kept), counts as not
   made. A created banner and a rerun one keep each other's announcement. When
   the same batch searched memory, the request rides on the recall's turn, so
   it is asked even if that turn is the last. A wake whose reply announced
   nothing, or made every call it announced, ends as before, with no added
   request.
3. **Only offered tools.** A tool the wake withheld (ad tools ruled out by the
   deterministic tier, a question that is not allowed) is never asked for:
   the model could only answer with a call that is rejected. The forced
   report, ad and reply retries that follow the main conversation offer
   fewer tools still, so they take no announcement turn.
4. **The prompt says it plainly.** The system prompt states the rule
   ("Make all calls side by side in ONE response: the wake ends with it unless
   you searched memory") and that nothing is told as done "unless its call is
   in that response". The two exceptions are said where they apply, not in the
   prompt: `search_goal_memory`'s description says to call it alone, before
   replying, and the forced banner reply says the banner's call was made
   earlier in the wake. Rewording the prompt's lines for them cost DeepSeek
   V4.1 Flash two scenarios (evaluation §8).
5. **The eval measures what production does, nearly.** `GoalAgentEvalStrategy`
   uses the same `GoalAnnouncedActions`, the wake's offered tools, production's
   parsers for banners, questions, next steps and facts, and its field checks
   for proposals and observations, and it takes announcements only from a
   reply production would accept. Ad reruns, retires, snoozes and reports
   depend on facts the eval does not model, so it counts them once they parse.
   The eval runs no forced retries, as before.

## Consequences

- A wake whose reply announced a missing call costs one more request. No
  other wake changes.
- A model can still promise and then decline on the extra turn. The reply is
  already accepted by then, so this narrows the failure rather than closing
  it.
- `announcedActions` is optional. A model that leaves it out gets no extra
  turn, which is the behaviour before this decision.
- The forced report and forced ad retries in `GoalAgentWorkflow` are
  unchanged. They act on deterministic facts, this turn acts on the model's
  own words, and either can make the call the other would have asked for.
