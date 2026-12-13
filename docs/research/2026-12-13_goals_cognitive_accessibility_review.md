# Goals and cognitive accessibility · 13 December 2026

**Make it easy to return to a goal, understand what counts and take one
manageable step.** Goals already helps people reconstruct what they meant
to do. The hardest part of the current experience is deciding which of
several messages to act on, especially after an interruption or a break.

Start with three changes that can be checked against the existing product.
Make the suggested target match the user's words, show recovery when the
evaluator detects it, and put filters next to the items they affect. Then
test a shorter path from a recommendation to an action.

## Scope and evidence

This is a heuristic review of the unified Goals experience. The findings
below were checked against [main at 4fb9c28558](https://github.com/matthiasn/lotti/commit/4fb9c28558ee210ecc8159d0f27f635324d653eb).
The review traced goal creation, evaluation, coaching instructions, logging
and reflection through the code and existing tests. It also inspected phone
and desktop renders from the demo fixtures. All 53 cases passed across the
four capture suites for the [overview](../../test/features/goals/ui/pages/unified_goals_page_screenshots_test.dart),
[goal rows](../../test/features/goals/ui/unified/goal_card_screenshots_test.dart),
[detail and history](../../test/features/goals/ui/pages/goal_agent_detail_page_screenshots_test.dart)
and [written check-in](../../test/features/goals/ui/checkins/goal_checkin_composer_screenshots_test.dart).
The creation flow was reviewed in source and tests.

The captures show layout and sample content. Their scripted agent replies
cannot establish how often live coaching is accurate or helpful. We did
not conduct participant sessions, test assistive technologies on devices
or measure outcomes. The effects on people and the proposed priorities
are hypotheses for product research.

## Strengths to preserve

| When someone needs… | What already helps |
| --- | --- |
| A way to think aloud or avoid typing | The [goal bar](../../lib/features/goals/ui/goal_action_bar.dart) offers voice and writing. [Check-in history](../../lib/features/goals/ui/checkins/goal_checkin_timeline.dart) lets people revisit dated entries and replay recordings. |
| Help remembering where they left off | The [briefing](../../lib/features/goals/ui/unified/goal_today_briefing_card.dart) emphasizes a concrete next step. A suggestion such as “Stretch for ten minutes after the morning swim” includes a duration and a cue. |
| Control over coaching | [About this goal](../../lib/features/goals/ui/charter/goal_charter_card.dart) lets people describe the purpose and the help they want. [What I've learned](../../lib/features/goals/ui/knowledge/goal_knowledge_section.dart) lets them inspect, correct and remove remembered facts. |
| Space for a subjective experience | [Daily reflection](../../lib/features/goals/ui/goal_assessment_widgets.dart) offers Met, Improving, Mixed and Missed. Someone can revisit a past day and disagree with the initial assessment. |
| Precise, predictable feedback | The [evaluation policy](../../lib/features/goals/evaluation/goal_track_policy.dart) distinguishes low data coverage, a shortfall and a recent return to pace. Detailed history gives people who enjoy analysis a reason to explore further. |

These needs overlap. A person who enjoys studying trends on Sunday may
want a single action on a busy Monday. Keep the detailed evidence available
and let people change how much guidance they see.

## Findings and recommendations

### 1. The setup example can produce the wrong commitment

Choose [“gym twice a week”](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/l10n/app_en.arb#L6112) with an
existing habit called Gym. The [example fills the text field](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/create_goal_agent_page.dart#L686).
The [matcher](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/create_goal_agent_page_internals.dart#L87)
recognizes Gym by word overlap and [sets a new habit target to three](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/create_goal_agent_page.dart#L248).
The target is editable. Catching the discrepancy requires remembering the
first screen while reading the second.

There is a second mismatch in the [confirmation wording](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/l10n/app_en.arb#L6240).
It promises a rolling week even though the form saves
[check-in minutes](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/goal_form_mapping.dart#L577)
and [time tracked by label](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/goal_form_mapping.dart#L659)
as daily targets.

**Recommendation.** Carry the frequency with each built-in example.
For free text, mark uncertain defaults as suggestions. Keep the original
intention visible next to a plain-language description of each saved rule.
For Gym, show “Go to the gym on two different days in any seven-day
period.” Verify the selected target, recap and saved rule agree, including
after going back to edit the intention.

### 2. A reflective goal is hard to start

Consider someone entering “I want to enjoy reading again” without an
existing habit or measurement. When nothing matches, the
[mapping step](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/create_goal_agent_mapping_step_part.dart#L628)
asks them to [“pick an observable proxy or rewrite the intention”](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/l10n/app_en.arb#L6237).
The [picker](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/create_goal_agent_pickers_part.dart#L218)
can track time spent checking in. Minutes spent writing tell us little
about whether reading feels enjoyable again.

**Recommendation.** First, replace the dead end with concrete choices.
Offer to connect a habit, track a measurement or explain how timed
check-ins work. Extend voice input to the initial intention.

**Research question.** Would a fourth option, “Help me think this
through”, be valuable in its own right? Prototype a goal that starts with
a purpose and a question, with measurement added later at the person's
request. Leave performance unrated while there is no agreed measure.
This would require a product decision about how such goals appear in
Today and when the agent should follow up.

### 3. The overview gives filters and counts unexpected meanings

On a phone, the first screen can contain the status filters, two Today
briefings and a habits summary before the list repeats the same goals.
Selecting Done can leave a goal marked Behind in view. The
[filter only changes habits outside goals](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/unified_goals_page.dart#L236).
With all habits assigned to goals, there may be no visible response.

The [summary](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/unified_goals_page.dart#L224)
also counts a skipped or failed ungrouped habit as handled. A skipped
habit in a goal still counts toward what is left. An
[existing test](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/test/features/goals/ui/pages/unified_goals_page_test.dart#L809)
documents that distinction. A person has to know how a habit is filed
to predict what “done today” means.

**Recommendation.** Put the filters beside “Not in a goal” and hide them
when that group is empty. Show completed, skipped and still open separately.
Keep a recorded miss distinct from an unrecorded day. A skip can close
today's decision without earning progress toward a target.

### 4. A useful next step still requires a second decision

Tapping a [Today recommendation](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/unified/goal_today_briefing_card.dart#L116)
opens the goal. The person must then find the relevant control among chat,
check-ins, reflection and logging. On a habit goal, [Log today](../../lib/features/goals/ui/goal_create_menu.dart)
is available through the plus menu. By comparison, an ungrouped habit
already offers a direct action on the overview.

There is also a timing issue. The [Today selection](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/logic/goal_today_briefing.dart#L89)
checks the report's day and goal version. It can still pair a current
status with advice written before a same-day completion. The
[detail page](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/pages/goal_agent_detail_page_cards_part.dart#L632)
knows when the report is out of date. Today lacks that cue.

**Recommendation.** Test one prominent next step with a way to see all
goals. For a known, unfinished habit, offer the existing
[logging action](../../lib/features/goals/ui/goal_log_today_sheet.dart).
For a question, offer Speak or Write. Keep a general suggestion descriptive
when the app cannot identify exactly what to record. After logging, show
the result immediately and suppress obsolete instructions while the
report catches up. Preserve the person's place on the page.

### 5. The interface hides evidence of a comeback

Take a rolling target of five practice days in seven. After four days off,
someone practices three days in a row. They have three of five days overall
and are back on pace in the [most recent three days](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/evaluation/goal_progress_evaluator.dart#L160).
The [policy](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/evaluation/goal_track_policy.dart#L73)
recognizes recovery when there is enough evidence. The [shared status labels](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/unified/unified_goal_status.dart#L26)
display that state as “At risk” and fold “Achieved” into “On track”.
The [briefing order](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/logic/goal_today_briefing.dart#L118)
also puts goals that are behind first.

That ordering can help someone seeking accountability. Someone returning
after an absence may see warnings before any acknowledgment of recent effort.

**Recommendation.** Show “Getting back on pace” and “Goal reached” in
the corresponding states. Keep the outstanding target visible. For a
rolling goal, explain which activity will stop counting next and when.
For example, “You stretched on Monday and Wednesday. Monday stops counting
next Monday.” Only promise a deadline when the schedule supports it.

The [coaching instructions](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/workflow/goal_agent_contract.dart#L410)
call for proactive reminders in several situations. Let people choose a
focus for Today. Test short coaching preferences such as “One step at a time”, “Show me the numbers” and “Only when I ask”.
Keep the free-text instructions for people who want finer control.

### 6. An interruption can erase a written check-in

The [composer](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/checkins/goal_checkin_composer.dart#L108)
starts timing when it opens. The person can pause or correct the duration.
A failed save keeps the text available, but [Close](https://github.com/matthiasn/lotti/blob/4fb9c28558ee210ecc8159d0f27f635324d653eb/lib/features/goals/ui/checkins/goal_checkin_composer.dart#L250)
leaves without saving a draft. Someone interrupted in the middle of a
thought may have to reconstruct the entire entry. A visible clock may help
one person judge elapsed time and make another feel rushed.

**Recommendation.** Offer to resume a private draft for the same goal
and make discarding it explicit. Keep unsaved text out of coaching and
progress. Let people hide the clock and review elapsed time before saving.
Check that a resumed draft excludes time away and saves exactly once.

## What to test before redesigning the overview

Compare the existing overview with a prototype that leads with one
action, shows what is already done, and keeps all goals and charts one
step away. Include an optional quieter day with fewer prompts and a
smaller suggested action. Keep the original target and history intact.

Recruit people with different preferences for speech, reading, numbers,
structure and reminders. Include people who experience interruptions,
fatigue or fluctuating attention. Use the same fictional goal histories
in both versions and alternate which version each person tries first.

| Give the participant this situation | Observe or ask |
| --- | --- |
| “Go to the gym twice a week. Set that up.” | Compare intended and saved frequency. Ask which days count without reopening setup. |
| “You want to enjoy reading again. How would you start?” | Can they express the purpose without choosing a measure they do not want? |
| “You have five minutes before leaving. Choose something you can do.” | Record time to first useful action, wrong turns and whether they can find the full list. |
| “You came back after two weeks away and have practiced three days in a row.” | Ask what changed, how the feedback feels and whether they would return tomorrow. |
| “Your count dropped overnight. Find out why.” | Can they identify the day that stopped counting and predict the next change? |
| “Leave halfway through a check-in, then come back.” | Check recovery of the words, elapsed time and number of saved entries. |
| “Give yourself a quiet weekend.” | Ask what will still appear, when reminders resume and whether targets changed. |

Record requests for help, confidence in the saved result and perceived
pressure alongside completion time. Review cases where people disagree.
If one group acts faster while another loses access to the evidence it
needs, keep both paths easy to find.
