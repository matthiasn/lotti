import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_entries.dart';

import '../../../helpers/entity_factories.dart';

const _ops = DayAgentCategory(id: 'c', name: 'Ops', colorHex: '5ED4B7');

TimeBlock _block(
  String id,
  String taskId,
  int hour, {
  TimeBlockState state = TimeBlockState.committed,
}) => TimeBlock(
  id: id,
  title: taskId,
  start: DateTime(2026, 6, 8, hour),
  end: DateTime(2026, 6, 8, hour + 1),
  type: TimeBlockType.manual,
  state: state,
  category: _ops,
  taskId: taskId,
);

AgendaItem _item(
  String id,
  String? taskId,
  List<String> blocks, {
  AgendaItemState state = AgendaItemState.open,
}) => AgendaItem(
  id: id,
  title: id,
  category: _ops,
  linkedBlockIds: blocks,
  taskId: taskId,
  state: state,
);

void main() {
  test('open planned tasks by time, then due ones not planned, then what is '
      'done; each task once, with its blocks', () {
    final draft = DraftPlan(
      dayDate: DateTime(2026, 6, 8),
      blocks: [
        _block('late', 'feed', 16),
        _block('noon', 'legal', 12),
        _block('early', 'feed', 9),
        _block('dropped', 'feed', 8, state: TimeBlockState.dropped),
        _block('morning', 'review', 7),
      ],
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 0,
      agendaItems: [
        _item('a', 'legal', ['noon']),
        // Two items of one task: half of it is still to do.
        _item('b', 'feed', ['late', 'dropped']),
        _item('c', 'feed', ['early'], state: AgendaItemState.done),
        _item('d', 'review', ['morning'], state: AgendaItemState.done),
        _item('lunch', null, const []),
      ],
    );

    final entries = dayBriefingEntries(draft, (
      notDone: [
        TestTaskFactory.create(id: 'cargo'),
        TestTaskFactory.create(id: 'feed'),
      ],
      done: [
        TestTaskFactory.create(id: 'post'),
        TestTaskFactory.create(id: 'review'),
      ],
    ));

    expect(
      [
        for (final e in entries)
          (e.taskId, e.done, e.blocks.map((b) => b.id).join(' ')),
      ],
      [
        ('feed', false, 'early late'),
        ('legal', false, 'noon'),
        ('cargo', false, ''),
        ('review', true, 'morning'),
        ('post', true, ''),
      ],
    );
  });
}
