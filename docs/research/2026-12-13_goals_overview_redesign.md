# A shorter path through Goals

Design investigation · 13 December 2026 · [Merged overview at 5a99734](https://github.com/matthiasn/lotti/commit/5a99734a9f70c560669bb14e15addabb45247cab)

**Test three persistent destinations first — Today, Goals and History.** Keep one scrollable page. Then test whether people want a shorter Today. Someone who wants to act can start immediately. Someone looking for a different goal or checking a number can bypass the coaching.

These are two separate decisions. The first is about access. The second determines which guidance people see and which questions they might miss.

## What gets in the way

The [original review](https://github.com/matthiasn/lotti/pull/5368) asked whether a prominent action could coexist with easy access to the full picture. [The merged changes](https://github.com/matthiasn/lotti/pull/5376) already let someone record an eligible habit or answer a question from Today. In the demo, the first **Mark done** label starts 262 logical pixels from the top of a phone. Adding four more briefings leaves that position unchanged.

**Finding a different goal gets harder as reports arrive.** The page presents two orders. Today starts with the goal furthest behind. The list below the habit summary keeps the order supplied by the active goals provider. In the example, reading is first in Today and third in the list. Swimming only appears in the list. Someone looking for swimming has to decide whether it is missing, whether to scroll, or whether the habit summary is the end of Goals.

**Four habits and three goals are different totals.** The summary includes an ungrouped habit, and several goals can refer to the same habit. Keep the word “habits” on the fraction. A jump to aggregate habit history must explain its scope. A goal's own history stays with that goal.

**Reducing the number of cards can privilege one way of thinking.** A completion button is easy to recognize. A question can be a better starting point for someone who thinks aloud, wants to reflect or cannot complete the habit today. Avoid choosing the lead simply because it has a checkbox.

## What we measured

The numbers below are vertical positions from the very top of the initial page, in logical pixels. A value above the viewport height means the destination begins below the first screen. “Rows” counts whole active goal rows inside the test viewport. Partial rows, system insets and navigation overlays are excluded from that count or absent from the harness.

| Screen | Today cards | Habit summary | Goal list | Rows | Ungrouped filter | Habit heatmap |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Phone, 402 × 874 | 0 | 82 | 239 | 3 | 707 | 877 |
| Phone | 1 | 334 | 491 | 2 | 959 | 1,129 |
| Phone | 2 | 478 | 635 | 1 | 1,103 | 1,273 |
| Phone | 6 | 1,230 | 1,387 | 0 | 2,363 | 2,533 |
| Phone, 2× text | 0 | 112 | 399 | 1 | 1,295 | 1,509 |
| Phone, 2× text | 1 | 666 | 953 | 0 | 1,849 | 2,063 |
| Phone, 2× text | 2 | 1,044 | 1,331 | 0 | 2,227 | 2,441 |
| Phone, 2× text | 6 | 2,988 | 3,275 | 0 | 5,235 | 5,449 |
| Desktop, 1,440 × 900 | 0 | 82 | 239 | 3 | 609 | 779 |
| Desktop | 1 | 294 | 451 | 3 | 821 | 991 |
| Desktop | 2 | 438 | 595 | 3 | 965 | 1,135 |
| Desktop | 6 | 1,110 | 1,267 | 0 | 2,041 | 2,211 |

Two observations change the design priority. At 2× text, **even one briefing pushes the list below the screen**. On desktop all three rows already fit with two briefings. Give people a reliable shortcut at every size and keep the fuller desktop view available.

## Three temporary Flutter prototypes

All three kept the list, summary, charts and goal routes. The header buttons jumped within the existing page. The examples fixed reading as the lead and stretching as the open question. The prototypes tested placement and navigation. They did not implement a general ranking policy.

| Layout | Phone list starts, 2 / 6 reports | Phone at 2×, 2 / 6 reports | Trade-off |
| --- | ---: | ---: | --- |
| Current | 635 / 1,387 | 1,331 / 3,275 | Direct responses to every displayed question. The list moves as cards accumulate. |
| A · One card and four jumps | 558 / 558 | 1,066 / 1,066 | The fixed Habits shortcut reaches ungrouped habits. The bar wraps at 2× and “Show more” gives no hint that a question awaits. |
| B · Lead plus full question | 702 / 750 | 1,384 / 1,440 | Speech and writing stay directly available. The extra ungrouped shortcut under the summary costs space. |
| C · Lead plus question preview | 598 / 598 | 1,126 / 1,126 | The person's question stays readable. Revealing the response controls costs one tap. Ungrouped habits require scrolling. |

In B and C the three jumps fit on one line in the English fixture. At 2×, tapping **Goals** brought the first row to y = 85, ending at 359. Tapping **History** brought the heatmap to y = 85. Both worked with two and six reports. The four-button version used another 60 pixels above those destinations. Even the shortest version moves the first action label down 19 pixels at ordinary phone size.

C saves just 37 pixels over the current two-report phone case. Its benefit is clearer with six reports, where the saving is 789 pixels. **Keep the full question by default for the first trial.** Test C as an optional quieter view on busy days. A quiet view should describe what it changes. Hiding briefing detail alone should never imply that notifications are paused.

## Recommended behavior

1. **Keep a stable way around the page.** Use anchored links with an accessible page title and section headings. Retain the current summary and list order. Label the chart destination as habit history in accessible text, and test that wording visibly. Keep an explicit route to “Not in a goal” from the summary when that group exists. Test translations and very large text before choosing the final header.
2. **Let the person choose today's focus.** Offer “Focus today” from a goal row. Keep that choice for the local day in the current profile. Let people change or clear it. A goal with no report can still show its name and a link to its details. Never invent instructions to fill the card. Only present actions supported by current evidence.
3. **Without a choice, offer a useful next step.** Consider both an unanswered question and a currently eligible habit. Use the existing urgency order to break ties. If nothing is actionable, show a calm recap or start with the list. Show how many other briefings and questions are available. “Show more” in the prototypes is too vague.
4. **After an action, leave the result in place.** Acknowledge a success, skip or miss without silently promoting a new demand. Offer another step on request. Keep the outstanding target and the recovery label visible. A synced clear must reopen the action. Changing day, profile or category access must remove an invalid focus.
5. **Protect the evidence.** Keep the weekly strips, trend, pending proposals and archive discoverable. Keep every chart and its time controls. When someone asks why a rolling count changed, route them to the affected goal. Explaining which day expired is a distinct follow-up.

### Preserve these implementation contracts

- The [page](https://github.com/matthiasn/lotti/blob/5a99734a9f70c560669bb14e15addabb45247cab/lib/features/goals/ui/pages/unified_goals_page.dart#L128-L240) filters visibility and recordability before rendering. Apply those rules before selecting or counting candidates, including a remembered focus. Keep ungrouped habit filters local.
- The [briefing selector](https://github.com/matthiasn/lotti/blob/5a99734a9f70c560669bb14e15addabb45247cab/lib/features/goals/logic/goal_today_briefing.dart#L89-L139) requires a same-day report for the current spec. A valid goal can have no briefing. Build navigation from visible identities. Avoid using the number of reports as the number of goals.
- The [action checks](https://github.com/matthiasn/lotti/blob/5a99734a9f70c560669bb14e15addabb45247cab/lib/features/goals/ui/unified/goal_today_briefing_card.dart#L250-L308) run after selection. Derive a shared action description before picking a lead. Keep the current write guards and freshness checks. Preserve the [row's spoken summary](https://github.com/matthiasn/lotti/blob/5a99734a9f70c560669bb14e15addabb45247cab/lib/features/goals/ui/unified/unified_goal_row.dart#L128-L157).
- Keep mounted content and stable keys during reloads. Preserve the visible row and keyboard focus when a report arrives above it. A jump needs to move assistive-technology focus to the destination and offer a way back. The temporary jumps only tested scroll position.

## What would justify shipping

First compare the merged page with the same page plus three jumps. Hold card order, coaching text and report count fixed. This isolates navigation from the effect of hiding information. Then compare a full question with a preview on busier days. Alternate order and use equivalent fictional histories to limit practice effects.

| Situation | What to observe | Reason to revise |
| --- | --- | --- |
| Find swimming when it has no report. A briefing arrives while reading. | First destination, wrong turns, scroll position and focus | Someone concludes the goal disappeared or loses their place. |
| Answer the stretch question while reading is first. | Discovery, speech versus writing, extra taps and perceived pressure | The preview conceals the question or makes one response mode hard to find. |
| Explain 1 of 4 habits alongside three goals. Find last week's evidence. | What each number means and whether the person reaches the right history | Someone mistakes a habit total for goal attainment or a skipped day for success. |
| Return after a break, choose one goal and log it. Then clear it on a second device. | Recognition of recovery, persistence of choice and correction behavior | The app pushes an unwanted next action, doubles a write or leaves a stale result. |
| Make a busy day quieter. Return tomorrow. | Expected notifications, targets and next-day behavior | The person expects reminders to stop or thinks the target changed. |

Include people who use large text, screen readers and keyboards, people who prefer speech or numerical detail, and people who experience interruptions or fatigue. Check small phones, long translated labels, reduced motion and a desktop sidebar. Record assistance, confidence and pressure alongside time and errors. Keep the full experience easy to reach if a shorter one helps some people and disadvantages others.

**Decision gate.** Advance the jumps if people can find a goal without a briefing and the right history more reliably while preserving first-action success. Keep question previews optional unless question discovery and answering remain reliable across groups. Any wrong-target write, visibility leak or lost draft blocks rollout.

## Evidence and limits

The investigation used the merged Flutter widgets, shared test fonts and penguin fixtures for 15 August 2026. The baseline varied the report count across zero, one, two and six. The first three cases kept three active goals and four habits. The stress case added four synthetic goal identities repeating a stretch habit and report to test vertical growth. It had seven rows, so comparisons of lower sections include both extra rows and extra briefings.

The final runs passed 12 baseline cases and 18 prototype cases through Dart MCP. Measurements used widget bounds before scrolling. The jump tests tapped real controls and checked destination visibility. The heatmap used an empty day series with a visible card. Captures used an isolated page without the full navigation shell, physical insets or desktop sidebar. The English 2× setting used linear text scaling. No participant sessions, screen-reader trials, real coaching or production performance measurements were conducted. The experiments establish layout and reachability. Effects on confidence, speed and cognitive effort remain hypotheses.
