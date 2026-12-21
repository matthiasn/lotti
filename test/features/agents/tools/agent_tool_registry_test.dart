import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';

// Per-tool schema assertions live alongside the source part files they cover:
//   * task_field_tool_definitions_test.dart
//   * task_checklist_tool_definitions_test.dart
//   * task_time_tool_definitions_test.dart
//   * task_planning_tool_definitions_test.dart
// This file covers registry-level invariants only.
void main() {
  group('AgentToolDefinition', () {
    test('stores name, description, and parameters', () {
      const def = AgentToolDefinition(
        name: 'my_tool',
        description: 'Does something useful.',
        parameters: {
          'type': 'object',
          'properties': {
            'arg1': {'type': 'string'},
          },
          'required': ['arg1'],
        },
      );

      expect(def.name, equals('my_tool'));
      expect(def.description, equals('Does something useful.'));
      expect(def.parameters['type'], equals('object'));
      expect(
        (def.parameters['properties'] as Map)['arg1'],
        equals({'type': 'string'}),
      );
      expect(def.parameters['required'], equals(['arg1']));
    });

    test('converts to the function tool the model is offered, as declared', () {
      const parameters = {
        'type': 'object',
        'properties': {
          'arg1': {'type': 'string'},
        },
      };
      const def = AgentToolDefinition(
        name: 'my_tool',
        description: 'Does something useful.',
        parameters: parameters,
      );

      final tool = def.toChatCompletionTool();

      expect(tool.type, 'function');
      expect(tool.function.name, 'my_tool');
      expect(tool.function.description, 'Does something useful.');
      expect(tool.function.parameters, parameters);
    });
  });

  group('AgentToolRegistry.taskAgentTools', () {
    test('contains exactly 33 tool definitions', () {
      expect(AgentToolRegistry.taskAgentTools, hasLength(33));
    });

    test(
      'offers reading and writing a version as the wake runs, neither of '
      'them a proposal',
      () {
        expect(
          AgentToolRegistry.taskAgentTools.map((t) => t.name),
          containsAll(<String>[
            TaskAgentToolNames.readDocument,
            TaskAgentToolNames.writeDocumentVersion,
          ]),
        );
        for (final name in [
          TaskAgentToolNames.readDocument,
          TaskAgentToolNames.writeDocumentVersion,
        ]) {
          expect(AgentToolRegistry.deferredTools, isNot(contains(name)));
          expect(
            AgentToolRegistry.individualConfirmTools,
            isNot(contains(name)),
          );
        }
      },
    );

    test(
      'a proposed document is deferred and confirmed only on its own: its '
      'Generate starts a writing call that can cost money — and a wake may '
      'propose several, one call each',
      () {
        expect(
          AgentToolRegistry.deferredTools,
          contains(TaskAgentToolNames.proposeDocument),
        );
        expect(
          AgentToolRegistry.individualConfirmTools,
          contains(TaskAgentToolNames.proposeDocument),
        );
        expect(
          AgentToolRegistry.repeatableDeferredTools,
          contains(TaskAgentToolNames.proposeDocument),
        );
      },
    );

    test('offers the three pull request tools, only the link deferred', () {
      expect(
        AgentToolRegistry.taskAgentTools.map((t) => t.name),
        containsAll(<String>[
          TaskAgentToolNames.getUnlinkedPullRequests,
          TaskAgentToolNames.linkPullRequest,
          TaskAgentToolNames.refreshPullRequests,
        ]),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.getUnlinkedPullRequests)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.refreshPullRequests)),
      );
    });

    test('all tools have non-empty name and description', () {
      for (final tool in AgentToolRegistry.taskAgentTools) {
        expect(tool.name, isNotEmpty, reason: 'Tool name must not be empty');
        expect(
          tool.description,
          isNotEmpty,
          reason: 'Tool description must not be empty for ${tool.name}',
        );
      }
    });

    test(
      'all tools have object-type parameter schemas with required fields',
      () {
        for (final tool in AgentToolRegistry.taskAgentTools) {
          // The shared recall tool takes keywords, a period or ids — any one
          // of them — so it can name none as required; its handler refuses a
          // call with none (`parseMemorySearchRequest`).
          if (tool.name == TaskAgentToolNames.searchMemory) {
            expect(tool.parameters['type'], 'object');
            expect(tool.parameters.containsKey('required'), isFalse);
            continue;
          }
          expect(
            tool.parameters['type'],
            equals('object'),
            reason: '${tool.name} parameters must be type=object',
          );
          expect(
            tool.parameters['properties'],
            isA<Map<String, dynamic>>(),
            reason: '${tool.name} must have properties',
          );
          expect(
            tool.parameters['required'],
            isA<List<dynamic>>(),
            reason: '${tool.name} must have required list',
          );
          final required = tool.parameters['required'] as List;
          final properties = tool.parameters['properties'] as Map;
          // A read-only tool such as get_category_projects takes no
          // arguments at all; any tool that takes some requires one.
          expect(
            required.isNotEmpty || properties.isEmpty,
            isTrue,
            reason: '${tool.name} must require at least one parameter',
          );
          expect(
            properties.keys,
            containsAll(required),
            reason: '${tool.name} may only require declared parameters',
          );
          expect(
            tool.parameters['additionalProperties'],
            isFalse,
            reason: '${tool.name} must disallow additional properties',
          );
        }
      },
    );

    test('tool names are unique', () {
      final names = AgentToolRegistry.taskAgentTools
          .map((t) => t.name)
          .toList();
      expect(names.toSet().length, equals(names.length));
    });

    group('TaskAgentToolNames constants', () {
      test('assignTaskLabel singular alias exists', () {
        expect(
          TaskAgentToolNames.assignTaskLabel,
          equals('assign_task_label'),
        );
      });

      test('drill-down tool constants exist', () {
        expect(TaskAgentToolNames.getTaskTldr, equals('get_task_tldr'));
        expect(TaskAgentToolNames.getTaskReport, equals('get_task_report'));
      });

      test('findRelatedTasks constant exists', () {
        expect(
          TaskAgentToolNames.findRelatedTasks,
          equals('find_related_tasks'),
        );
      });
    });
  });

  group('AgentToolRegistry.deferredTools', () {
    test('contains exactly 18 deferred tool names', () {
      expect(AgentToolRegistry.deferredTools, hasLength(18));
    });

    test('includes all expected deferred tool names', () {
      expect(
        AgentToolRegistry.deferredTools,
        containsAll(<String>[
          TaskAgentToolNames.assignTaskLabels,
          TaskAgentToolNames.setTaskTitle,
          TaskAgentToolNames.updateTaskEstimate,
          TaskAgentToolNames.updateTaskDueDate,
          TaskAgentToolNames.updateTaskPriority,
          TaskAgentToolNames.setTaskStatus,
          TaskAgentToolNames.addMultipleChecklistItems,
          TaskAgentToolNames.updateChecklistItems,
          TaskAgentToolNames.setTaskLanguage,
          TaskAgentToolNames.createFollowUpTask,
          TaskAgentToolNames.linkTask,
          TaskAgentToolNames.setTaskProject,
          TaskAgentToolNames.createTaskProject,
          TaskAgentToolNames.linkPullRequest,
          TaskAgentToolNames.migrateChecklistItems,
          TaskAgentToolNames.createTimeEntry,
          TaskAgentToolNames.updateTimeEntry,
          TaskAgentToolNames.proposeDocument,
        ]),
      );
    });

    test('no longer lists the retired running-timer tool', () {
      // A call under the retired name is upgraded to update_time_entry
      // before this set is consulted, so it is still deferred.
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.updateRunningTimer)),
      );
      expect(
        AgentToolRegistry.taskAgentTools.map((t) => t.name),
        isNot(contains(TaskAgentToolNames.updateRunningTimer)),
      );
    });

    test('does not include immediate tools', () {
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.updateReport)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.recordObservations)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.getTaskTldr)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.getTaskReport)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.findRelatedTasks)),
      );
      expect(
        AgentToolRegistry.deferredTools,
        isNot(contains(TaskAgentToolNames.requestAttention)),
      );
    });
  });

  group('AgentToolRegistry.explodedBatchTools', () {
    test('contains exactly 5 entries', () {
      expect(AgentToolRegistry.explodedBatchTools, hasLength(5));
    });

    test('addMultipleChecklistItems maps to items key', () {
      expect(
        AgentToolRegistry.explodedBatchTools,
        containsPair(TaskAgentToolNames.addMultipleChecklistItems, 'items'),
      );
    });

    test('updateChecklistItems maps to items key', () {
      expect(
        AgentToolRegistry.explodedBatchTools,
        containsPair(TaskAgentToolNames.updateChecklistItems, 'items'),
      );
    });

    test('assignTaskLabels maps to labels key', () {
      expect(
        AgentToolRegistry.explodedBatchTools,
        containsPair(TaskAgentToolNames.assignTaskLabels, 'labels'),
      );
    });

    test('migrateChecklistItems maps to items key', () {
      expect(
        AgentToolRegistry.explodedBatchTools,
        containsPair(TaskAgentToolNames.migrateChecklistItems, 'items'),
      );
    });

    test('createTimeEntry maps to entries key', () {
      expect(
        AgentToolRegistry.explodedBatchTools,
        containsPair(TaskAgentToolNames.createTimeEntry, 'entries'),
      );
    });
  });

  group('repeatableDeferredTools', () {
    test('holds every batch tool and the multi-call tools, nothing else', () {
      expect(AgentToolRegistry.repeatableDeferredTools, {
        ...AgentToolRegistry.explodedBatchTools.keys,
        TaskAgentToolNames.createFollowUpTask,
        TaskAgentToolNames.linkTask,
        TaskAgentToolNames.updateTimeEntry,
        TaskAgentToolNames.proposeDocument,
      });
    });

    test('is a subset of the deferred tools', () {
      expect(
        AgentToolRegistry.deferredTools,
        containsAll(AgentToolRegistry.repeatableDeferredTools),
      );
    });
  });

  group('soulEvolutionAgentTools', () {
    test('excludes propose_directives', () {
      final tools = AgentToolRegistry.soulEvolutionAgentTools;

      final names = tools.map((t) => t.name).toList();
      expect(names, isNot(contains('propose_directives')));
    });

    test('includes propose_soul_directives and other evolution tools', () {
      final tools = AgentToolRegistry.soulEvolutionAgentTools;
      final names = tools.map((t) => t.name).toSet();

      expect(names, contains('propose_soul_directives'));
      expect(names, contains('record_evolution_note'));
      expect(names, contains('publish_ritual_recap'));
    });

    test('has fewer tools than evolutionAgentTools', () {
      expect(
        AgentToolRegistry.soulEvolutionAgentTools.length,
        lessThan(AgentToolRegistry.evolutionAgentTools.length),
      );
    });
  });

  group('withChoices (ADR 0187)', () {
    const args = <String, dynamic>{'newTitle': 'Notes', 'skillId': 'a'};

    test('applies an allowed choice and drops one chosen as null', () {
      expect(
        AgentToolRegistry.withChoices(
          TaskAgentToolNames.proposeDocument,
          args,
          {
            'skillId': null,
            'modelId': 'm-writer',
            'thinkingMode': 'high',
            'sources': ['linkedTasks'],
            'imageIds': ['image-1'],
          },
        ),
        {
          'newTitle': 'Notes',
          'modelId': 'm-writer',
          'thinkingMode': 'high',
          'sources': ['linkedTasks'],
          'imageIds': ['image-1'],
        },
      );
    });

    test('leaves the arguments as they are without choices', () {
      expect(
        AgentToolRegistry.withChoices(
          TaskAgentToolNames.proposeDocument,
          args,
          null,
        ),
        same(args),
      );
    });

    test('throws for an argument the tool does not let the user choose', () {
      expect(
        () => AgentToolRegistry.withChoices(
          TaskAgentToolNames.proposeDocument,
          args,
          {'newTitle': 'Other'},
        ),
        throwsArgumentError,
      );
      expect(
        () => AgentToolRegistry.withChoices(
          TaskAgentToolNames.setTaskStatus,
          const {'status': 'DONE'},
          {'status': 'OPEN'},
        ),
        throwsArgumentError,
      );
    });
  });
}
