import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/task_observation_contract.dart';

void main() {
  group('task planning, attention & reporting tool definitions', () {
    for (final (name, depth) in [
      (TaskAgentToolNames.getTaskTldr, 'TL;DR'),
      (TaskAgentToolNames.getTaskReport, 'whole latest report'),
    ]) {
      group(name, () {
        late AgentToolDefinition tool;

        setUp(() {
          tool = AgentToolRegistry.taskAgentTools.firstWhere(
            (t) => t.name == name,
          );
        });

        test('reads only a linked task or one a search of this wake '
            'returned, at its own depth', () {
          expect(tool.description, contains('listed in Linked Tasks'));
          expect(tool.description, contains('returned by find_related_tasks'));
          expect(tool.description, contains(depth));
        });

        test('takes exactly one required string taskId', () {
          final properties = tool.parameters['properties'] as Map;
          expect(properties.keys, ['cursor', 'taskId']);
          expect((properties['taskId'] as Map)['type'], equals('string'));
          expect(tool.parameters['required'], ['taskId']);
          expect(tool.parameters['additionalProperties'], isFalse);
        });
      });
    }

    test('the full report is the deeper read, after the TL;DR', () {
      final report = AgentToolRegistry.taskAgentTools.firstWhere(
        (t) => t.name == TaskAgentToolNames.getTaskReport,
      );
      expect(report.description, contains('only when the TL;DR'));
    });

    group('find_related_tasks', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == TaskAgentToolNames.findRelatedTasks,
        );
      });

      test('is for notes that refer to other work, never speculative', () {
        expect(tool.description, contains('by meaning'));
        expect(tool.description, contains('do not search speculatively'));
        expect(tool.description, contains('link_task'));
      });

      test('requires only a string query', () {
        final properties = tool.parameters['properties'] as Map;
        expect(properties.keys, ['query']);
        expect((properties['query'] as Map)['type'], equals('string'));
        expect(tool.parameters['required'], ['query']);
      });
    });

    group('request_attention', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == TaskAgentToolNames.requestAttention,
        );
      });

      test('has correct name and planner-facing description', () {
        expect(tool.name, equals(TaskAgentToolNames.requestAttention));
        expect(tool.description, contains('day planner'));
        expect(tool.description, contains('Attention Requests'));
        expect(tool.description, contains('specific scheduling request'));
        expect(
          tool.description,
          contains('Set P1, due Friday, estimate two hours'),
        );
        expect(tool.description, contains('Reserve two hours on Friday'));
        expect(
          tool.description,
          contains('not by themselves scheduling intent'),
        );
      });

      test('keeps unscheduled follow-up work out of the planner', () {
        expect(
          tool.description,
          contains('investigation or checklist follow-up'),
        );
        expect(tool.description, contains('leave that work on the task'));
        expect(tool.description, contains('Never invent a deadline'));
      });

      test('requires bounded claim fields', () {
        final required = tool.parameters['required'] as List;
        expect(
          required,
          containsAll([
            'requestedMinutes',
            'impact',
            'urgency',
            'energyFit',
            'rationale',
          ]),
        );

        final properties = tool.parameters['properties'] as Map;
        final minutes = properties['requestedMinutes'] as Map;
        expect(minutes['type'], equals('integer'));
        expect(minutes['minimum'], equals(1));
        expect(minutes['maximum'], equals(1440));
        final impact = properties['impact'] as Map;
        expect(impact['minimum'], equals(1));
        expect(impact['maximum'], equals(5));
        final urgency = properties['urgency'] as Map;
        expect(urgency['minimum'], equals(1));
        expect(urgency['maximum'], equals(5));
      });

      test('declares energy and scope enums', () {
        final properties = tool.parameters['properties'] as Map;
        expect(
          (properties['energyFit'] as Map)['enum'],
          equals(['low', 'neutral', 'high']),
        );
        expect(
          (properties['scopeKind'] as Map)['enum'],
          equals(['day', 'dateRange', 'deadline', 'recurrence']),
        );
      });

      test('is immediate, not a user-confirmed deferred tool', () {
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.requestAttention)),
        );
      });
    });

    group('resolve_attention_request', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == TaskAgentToolNames.resolveAttentionRequest,
        );
      });

      test('has correct name and maintenance description', () {
        expect(tool.name, equals(TaskAgentToolNames.resolveAttentionRequest));
        expect(tool.description, contains('own active attention requests'));
        expect(tool.description, contains('request_attention'));
      });

      test('requires request id, status, and reason', () {
        final required = tool.parameters['required'] as List;
        expect(required, containsAll(['requestId', 'status', 'reason']));

        final properties = tool.parameters['properties'] as Map;
        expect((properties['requestId'] as Map)['type'], equals('string'));
        expect((properties['reason'] as Map)['maxLength'], equals(500));
      });

      test('declares safe task-agent disposition statuses', () {
        final properties = tool.parameters['properties'] as Map;
        expect(
          (properties['status'] as Map)['enum'],
          equals([
            'withdrawn',
            'satisfied',
            'partiallySatisfied',
            'deferred',
          ]),
        );
      });

      test('is immediate, not a user-confirmed deferred tool', () {
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.resolveAttentionRequest)),
        );
      });
    });

    group('update_report', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == 'update_report',
        );
      });

      test('has correct name and description', () {
        expect(tool.name, equals('update_report'));
        expect(tool.description, contains('no report exists'));
        expect(tool.description, contains('material task change'));
        expect(tool.description, contains('plain-text note'));
        expect(tool.description, isNot(contains('end of every wake')));
      });

      test('requires oneLiner, tldr, and sections parameters', () {
        final properties = tool.parameters['properties'] as Map;
        final oneLinerProp = properties['oneLiner'] as Map;
        expect(oneLinerProp['type'], equals('string'));
        final tldrProp = properties['tldr'] as Map;
        expect(tldrProp['type'], equals('string'));
        final sectionsProp = properties['sections'] as Map;
        expect(sectionsProp['type'], equals('array'));
        final section = sectionsProp['items'] as Map;
        expect(
          ((section['properties'] as Map)['kind'] as Map)['enum'],
          ['points', 'checklist', 'text'],
        );
        expect(section['required'], ['kind']);
        expect(
          tool.parameters['required'],
          ['oneLiner', 'tldr', 'sections'],
        );
        expect(properties.containsKey('content'), isFalse);
        expect(properties.containsKey('markdown'), isFalse);
      });
    });

    group('record_observations', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == 'record_observations',
        );
      });

      test('has correct name and description', () {
        expect(tool.name, equals('record_observations'));
        expect(tool.description, contains('observations'));
      });

      test('uses the shared observations schema, closed to other properties '
          'as every task tool is', () {
        final properties = tool.parameters['properties'] as Map;
        final items = (properties['observations'] as Map)['items'] as Map;
        final text = (items['properties'] as Map)['text'] as Map;
        final textDescription = text['description'] as String;

        expect(
          tool.parameters,
          recordObservationsParameters(
            textDescription: textDescription,
            maxItems: taskObservationMaxItems,
          ),
        );
        expect(
          (properties['observations'] as Map)['maxItems'],
          taskObservationMaxItems,
        );
        expect(
          textDescription,
          contains('at most $taskObservationMaxChars characters'),
        );
      });

      test('steers away from restating state and repeating notes', () {
        expect(tool.description, contains('Never restate task'));
        expect(tool.description, contains('[[supersedes:'));
        expect(tool.description, isNot(contains('full paragraph')));
      });
    });

    group('retract_suggestions tool', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == TaskAgentToolNames.retractSuggestions,
        );
      });

      test('has correct name', () {
        expect(tool.name, equals(TaskAgentToolNames.retractSuggestions));
        expect(tool.name, equals('retract_suggestions'));
      });

      test('requires proposals array', () {
        final required = tool.parameters['required'] as List;
        expect(required, contains('proposals'));
      });

      test('proposals array has minItems: 1', () {
        final properties = tool.parameters['properties'] as Map;
        final proposalsProp = properties['proposals'] as Map;
        expect(proposalsProp['type'], equals('array'));
        expect(proposalsProp['minItems'], equals(1));
      });

      test('proposals items require fingerprint and reason', () {
        final properties = tool.parameters['properties'] as Map;
        final proposalsProp = properties['proposals'] as Map;
        final itemSchema = proposalsProp['items'] as Map;
        final itemRequired = itemSchema['required'] as List;
        expect(itemRequired, containsAll(['fingerprint', 'reason']));
      });

      test('reason has minLength: 1 and maxLength: 500', () {
        final properties = tool.parameters['properties'] as Map;
        final proposalsProp = properties['proposals'] as Map;
        final itemSchema = proposalsProp['items'] as Map;
        final itemProps = itemSchema['properties'] as Map;
        final reasonProp = itemProps['reason'] as Map;
        expect(reasonProp['type'], equals('string'));
        expect(reasonProp['minLength'], equals(1));
        expect(reasonProp['maxLength'], equals(500));
      });

      test('fingerprint is a string property', () {
        final properties = tool.parameters['properties'] as Map;
        final proposalsProp = properties['proposals'] as Map;
        final itemSchema = proposalsProp['items'] as Map;
        final itemProps = itemSchema['properties'] as Map;
        expect((itemProps['fingerprint'] as Map)['type'], equals('string'));
      });

      test('is not in deferredTools (immediate retraction)', () {
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.retractSuggestions)),
        );
      });
    });

    group('flag_unmet_request', () {
      late AgentToolDefinition tool;

      setUp(() {
        tool = AgentToolRegistry.taskAgentTools.firstWhere(
          (t) => t.name == TaskAgentToolNames.flagUnmetRequest,
        );
      });

      test('is for a completed wake whose request did not complete, not '
          'for waiting work or pending proposals', () {
        expect(tool.description, contains('your wake completes'));
        expect(tool.description, contains('frustrated'));
        expect(tool.description, contains('until the user clears it'));
        expect(tool.description, contains('merely waiting on someone'));
        expect(tool.description, contains('awaiting the user'));
        expect(tool.description, contains('Unmet Request section'));
      });

      test('requires a user-facing reason and private details, closed to '
          'other properties', () {
        final properties = tool.parameters['properties'] as Map;
        expect(properties.keys, unorderedEquals(['reason', 'details']));
        expect((properties['reason'] as Map)['type'], 'string');
        expect((properties['details'] as Map)['type'], 'string');
        expect(tool.parameters['required'], ['reason', 'details']);
        expect(tool.parameters['additionalProperties'], isFalse);
      });

      test('acts at once, never as a proposal awaiting confirmation', () {
        expect(
          AgentToolRegistry.deferredTools,
          isNot(contains(TaskAgentToolNames.flagUnmetRequest)),
        );
      });
    });
  });
}
