// Scripted fixture data for the mock day agent — categories, the demo
// task corpus, per-task scripted outcomes, and the shared agenda roll-up.
//
// A standalone library (no longer a `part`) so the capture and planning
// collaborators can share the same scripted data without a part-file web.
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

/// Scripted "Work" category.
const mockWorkCategory = DayAgentCategory(
  id: 'cat_work',
  name: 'Work',
  colorHex: '5ED4B7',
);

/// Scripted "Health" category.
const mockHealthCategory = DayAgentCategory(
  id: 'cat_health',
  name: 'Health',
  colorHex: '7AB889',
);

/// Scripted "Buffer" category.
const mockBufferCategory = DayAgentCategory(
  id: 'cat_buffer',
  name: 'Buffer',
  colorHex: '8E8E8E',
);

/// Scripted shutdown outcome blurb for [taskId], or `null` when none.
String? scriptedOutcome(String taskId) {
  switch (taskId) {
    case 't_deck_review':
      return 'Deck reviewed by Sarah, sent to leadership.';
    case 't_onboarding_doc':
      return 'Onboarding doc back on track — picked up where you left off.';
    case 't_morning_run':
      return '5 km logged before the day starts.';
  }
  return null;
}

/// Scripted progress fraction for [taskId], or `null` when none.
double? scriptedProgress(String taskId) {
  switch (taskId) {
    case 't_onboarding_doc':
      return 0.4;
    case 't_deck_review':
      return 0.6;
  }
  return null;
}

/// Roll the placed blocks up into one [AgendaItem] per task. Blocks
/// without a taskId (buffers, calendar events) are not surfaced on
/// the Agenda — that screen is intent-first.
List<AgendaItem> agendaFor(List<TimeBlock> blocks) {
  final byTask = <String, List<TimeBlock>>{};
  for (final block in blocks) {
    final id = block.taskId;
    if (id == null) continue;
    byTask.putIfAbsent(id, () => <TimeBlock>[]).add(block);
  }

  AgendaItem buildItem(String taskId, List<TimeBlock> linked) {
    final outcome = scriptedOutcome(taskId);
    final estimate = linked.fold<int>(
      0,
      (acc, b) => acc + b.duration.inMinutes,
    );
    final state = linked.any((b) => b.state == TimeBlockState.inProgress)
        ? AgendaItemState.inProgress
        : AgendaItemState.open;
    return AgendaItem(
      id: 'agenda_$taskId',
      taskId: taskId,
      title: linked.first.title,
      category: linked.first.category,
      linkedBlockIds: linked.map((b) => b.id).toList(),
      outcome: outcome,
      totalEstimateMinutes: estimate,
      progress: scriptedProgress(taskId),
      state: state,
    );
  }

  return byTask.entries
      .map((entry) => buildItem(entry.key, entry.value))
      .toList();
}

/// The scripted plan the mock planner used to draft for [dayDate]: a deck
/// block, invoices, a buffer, a calendar sync and an onboarding block, with
/// energy bands and three actual blocks.
DraftPlan scriptedDraftPlan(DateTime dayDate) {
  final start = DateTime(dayDate.year, dayDate.month, dayDate.day);
  DateTime at(int hour, int minute) =>
      start.add(Duration(hours: hour, minutes: minute));

  final blocks = <TimeBlock>[
    TimeBlock(
      id: 'b_deep_work',
      title: 'Send the leadership deck to Sarah',
      start: at(8, 30),
      end: at(10, 30),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: mockWorkCategory,
      taskId: 't_deck_review',
      reason:
          'Your deepest focus runs 8:30–10:30. Pulling this in before '
          'the 11am ping from Sarah.',
      sessionIndex: 3,
      sessionTotal: 4,
    ),
    TimeBlock(
      id: 'b_invoices',
      title: 'Review outstanding invoices',
      start: at(10, 45),
      end: at(11, 30),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: mockWorkCategory,
      reason:
          'You said "before eleven" — sliding right after the deck '
          'with a 15-min buffer.',
    ),
    TimeBlock(
      id: 'b_buffer_lunch',
      title: 'Buffer',
      start: at(11, 30),
      end: at(12, 30),
      type: TimeBlockType.buffer,
      state: TimeBlockState.drafted,
      category: mockBufferCategory,
    ),
    TimeBlock(
      id: 'b_team_sync',
      title: 'Team sync — pricing',
      start: at(13, 0),
      end: at(13, 30),
      type: TimeBlockType.cal,
      state: TimeBlockState.committed,
      category: mockWorkCategory,
    ),
    TimeBlock(
      id: 'b_run_review',
      title: 'Onboarding doc — second wind',
      start: at(15, 30),
      end: at(16, 30),
      type: TimeBlockType.ai,
      state: TimeBlockState.drafted,
      category: mockWorkCategory,
      taskId: 't_onboarding_doc',
      reason:
          'You started this on Wednesday and stopped 40m in. Placing it '
          'in your 3pm second-wind window.',
    ),
  ];

  final allBlocks = [...blocks]..sort((a, b) => a.start.compareTo(b.start));

  final bands = [
    EnergyBand(
      start: at(7, 0),
      end: at(10, 30),
      level: EnergyLevel.high,
      label: 'HIGH ENERGY',
    ),
    EnergyBand(
      start: at(13, 0),
      end: at(15, 0),
      level: EnergyLevel.low,
      label: 'LOW ENERGY',
    ),
    EnergyBand(
      start: at(15, 0),
      end: at(17, 0),
      level: EnergyLevel.secondWind,
      label: 'SECOND WIND',
    ),
  ];

  final scheduled = allBlocks
      .where((b) => b.state != TimeBlockState.dropped)
      .fold<int>(0, (acc, b) => acc + b.duration.inMinutes);

  final actualBlocks = <TimeBlock>[
    TimeBlock(
      id: 'a_deck_review',
      title: 'Deck review — Q2 leadership update',
      start: at(8, 35),
      end: at(10, 10),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: mockWorkCategory,
      taskId: 't_deck_review',
    ),
    TimeBlock(
      id: 'a_morning_run',
      title: 'Morning run · 5km',
      start: at(12, 5),
      end: at(12, 33),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: mockHealthCategory,
      taskId: 't_morning_run',
    ),
    TimeBlock(
      id: 'a_onboarding',
      title: 'Finish the Onboarding doc',
      start: at(15, 35),
      end: at(16, 15),
      type: TimeBlockType.manual,
      state: TimeBlockState.inProgress,
      category: mockWorkCategory,
      taskId: 't_onboarding_doc',
    ),
  ];

  return DraftPlan(
    dayDate: start,
    blocks: allBlocks,
    actualBlocks: actualBlocks,
    bands: bands,
    capacityMinutes: 480,
    scheduledMinutes: scheduled,
    agendaItems: agendaFor(allBlocks),
  );
}
