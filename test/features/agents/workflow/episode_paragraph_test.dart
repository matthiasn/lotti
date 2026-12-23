import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';

void main() {
  test('is one paragraph, or nothing', () {
    expect(
      episodeFrom(' A Saturday\nin March.\n\nCold. '),
      'A Saturday in March. Cold.',
    );
    for (final none in [null, '', ' \n ', 7]) {
      expect(episodeFrom(none), isNull);
    }
  });

  test('a project is finished once it is completed or archived', () {
    final at = DateTime(2026, 6, 3);
    ProjectStatus status(
      ProjectStatus Function({
        required String id,
        required DateTime createdAt,
        required int utcOffset,
      })
      make,
    ) => make(id: 's', createdAt: at, utcOffset: 0);
    expect(isFinishedProject(status(ProjectStatus.completed)), isTrue);
    expect(isFinishedProject(status(ProjectStatus.archived)), isTrue);
    expect(isFinishedProject(status(ProjectStatus.active)), isFalse);
    expect(isFinishedProject(status(ProjectStatus.monitoring)), isFalse);
    expect(isFinishedProject(null), isFalse);
  });

  test('both report tools ask for it, and neither fails without it', () {
    for (final (tools, name) in [
      (eventAgentTools, EventAgentToolNames.updateReport),
      (projectAgentTools, ProjectAgentToolNames.updateProjectReport),
    ]) {
      final parameters = tools
          .singleWhere((tool) => tool.name == name)
          .parameters;
      final episode = (parameters['properties']! as Map)['episode']! as Map;
      expect(episode['description'], contains('went wrong on the way'));
      expect(parameters['required'], isNot(contains('episode')));
    }
  });
}
