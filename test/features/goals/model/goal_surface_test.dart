import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';

void main() {
  // Goal ids are UUIDs: hyphens, and a digit may lead.
  const first = '0f6c1d2e-3a4b-4c5d-8e9f-a1b2c3d4e5f6';
  const second = 'b7e8f9a0-1b2c-4d3e-9f4a-5b6c7d8e9f0a';

  test('names one block per goal, in order, and reads them back', () {
    final surface = goalTodaySurface(
      surfaceId: 'today',
      goalIds: [second, first],
    );

    expect(surface.surfaceId, 'today');
    expect(surface.wordsOnly, isFalse);
    expect(goalSurfaceBlocks(surface), [
      (component: GoalBlockComponents.today, goalId: second),
      (component: GoalBlockComponents.today, goalId: first),
    ]);
  });

  test('is a surface the goal block catalog draws: the processor takes it, '
      "whatever a goal's id looks like", () {
    final processor = MessageProcessor<ComponentImplementation>(
      catalogs: [goalBlockCatalog],
    );
    addTearDown(processor.dispose);

    processor.processMessages([
      goalTodaySurface(surfaceId: 'today', goalIds: [first, second]).message,
    ]);

    expect(processor.model.getSurface('today'), isNotNull);
  });

  test('a goal keeps its component when the goals around it change, so its '
      'block is updated in place', () {
    Object? idOf(AgentReplySurface surface, String goalId) =>
        ((surface.message['createSurface']! as Map)['components']! as List)
            .cast<Map<String, Object?>>()
            .singleWhere((component) => component['goalId'] == goalId)['id'];

    expect(
      idOf(goalTodaySurface(surfaceId: 's', goalIds: [first, second]), second),
      idOf(goalTodaySurface(surfaceId: 's', goalIds: [second]), second),
    );
  });

  test('a surface of another shape has no goal blocks', () {
    expect(
      goalSurfaceBlocks(
        AgentReplySurface.compose(surfaceId: 'reply', text: 'Hello'),
      ),
      isEmpty,
    );
    expect(goalSurfaceBlocks(const AgentReplySurface({})), isEmpty);
    expect(
      goalSurfaceBlocks(
        const AgentReplySurface({
          'createSurface': {'surfaceId': 's', 'components': 'none'},
        }),
      ),
      isEmpty,
    );
  });
}
