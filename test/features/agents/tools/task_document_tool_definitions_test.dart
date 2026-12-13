import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';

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
      'requires the whole text and its summary; the document or a new title '
      'is the handler’s check, never a schema guess',
      () {
        expect(tool.parameters['required'], ['markdown', 'changeSummary']);
        expect((tool.parameters['properties'] as Map).keys, [
          'documentId',
          'newTitle',
          'markdown',
          'changeSummary',
        ]);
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

  group('write_document_with_skill', () {
    final tool = toolNamed(TaskAgentToolNames.writeDocumentWithSkill);

    test(
      "takes the skill, a title and the request; the text is not the agent's",
      () {
        expect(tool.parameters['required'], ['skillId', 'newTitle', 'request']);
        expect((tool.parameters['properties'] as Map).keys, [
          'skillId',
          'newTitle',
          'request',
        ]);
        expect(tool.parameters['additionalProperties'], isFalse);
        expect(
          tool.description,
          contains('Do not write the document yourself'),
        );
        expect(
          tool.description,
          contains(TaskAgentToolNames.writeDocumentVersion),
        );
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.writeDocumentWithSkill)),
        );
      },
    );
  });

  group('propose_document', () {
    final tool = toolNamed(TaskAgentToolNames.proposeDocument);

    test(
      'takes a title and the request; the skill is only a guess the user '
      'can change, and nothing is written until the user starts it',
      () {
        expect(tool.parameters['required'], ['newTitle', 'request']);
        expect((tool.parameters['properties'] as Map).keys, [
          'skillId',
          'newTitle',
          'request',
        ]);
        expect(tool.parameters['additionalProperties'], isFalse);
        expect(
          tool.description,
          contains('nothing is written or charged until then'),
        );
        expect(
          tool.description,
          contains(TaskAgentToolNames.writeDocumentWithSkill),
        );
      },
    );
  });
}
