import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/task_document_tool_definitions.dart';

void main() {
  AgentToolDefinition toolNamed(String name) =>
      AgentToolRegistry.taskAgentTools.singleWhere((t) => t.name == name);

  group('read_document', () {
    final tool = toolNamed(TaskAgentToolNames.readDocument);

    test('takes a document id and optional cursor and is read-only', () {
      expect(tool.parameters['required'], ['documentId']);
      expect((tool.parameters['properties'] as Map).keys, [
        'cursor',
        'documentId',
      ]);
      expect(tool.parameters['additionalProperties'], isFalse);
      expect(tool.description, startsWith('Read-only.'));
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.readDocument)),
      );
    });
  });

  group('write_document_version', () {
    final tool = toolNamed(TaskAgentToolNames.writeDocumentVersion);

    test(
      'revises a listed document with its whole text and a summary, and '
      'never creates one: a new document is proposed (ADR 0189)',
      () {
        expect(tool.parameters['required'], [
          'documentId',
          'markdown',
          'changeSummary',
        ]);
        expect((tool.parameters['properties'] as Map).keys, [
          'documentId',
          'markdown',
          'changeSummary',
        ]);
        expect(tool.description, contains('never creates a document'));
        expect(
          tool.description,
          contains(TaskAgentToolNames.proposeDocument),
        );
        expect(tool.parameters['additionalProperties'], isFalse);
      },
    );

    test(
      'writes at once, and says so: only when the user asked, never because '
      'new material arrived',
      () {
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.writeDocumentVersion)),
        );
        expect(tool.description, contains('Only when the user asked'));
        expect(tool.description, contains('never because new material'));
        expect(tool.description, contains('with no confirmation'));
        expect(tool.description, contains('stay in its history'));
      },
    );
  });

  group('propose_document', () {
    final tool = toolNamed(TaskAgentToolNames.proposeDocument);

    test(
      'is how every new document is created: a title, the request and '
      'the skill that fits, which the user can change; nothing is written '
      'until the user starts it',
      () {
        expect(tool.parameters['required'], ['newTitle', 'request']);
        expect((tool.parameters['properties'] as Map).keys, [
          'skillId',
          'newTitle',
          'request',
          'openQuestions',
        ]);
        expect(tool.parameters['additionalProperties'], isFalse);
        expect(
          tool.description,
          contains('nothing is written or charged until then'),
        );
        expect(tool.description, contains('Every new document'));
        expect(
          tool.description,
          contains('call this once for each, each with its own title'),
        );
        expect(
          (tool.parameters['properties'] as Map)['skillId'].toString(),
          contains('general writing skill'),
        );
      },
    );

    test('the questions it leaves open are read as they were asked, and none '
        'where a model filled in something else', () {
      expect(
        proposedOpenQuestions({
          'openQuestions': [' Who opens the door? ', '', 7],
        }),
        ['Who opens the door?'],
      );
      expect(proposedOpenQuestions({'openQuestions': 'Who?'}), isNull);
      expect(proposedOpenQuestions({'openQuestions': <String>[]}), isNull);
      expect(proposedOpenQuestions(const {}), isNull);
    });
  });
}
