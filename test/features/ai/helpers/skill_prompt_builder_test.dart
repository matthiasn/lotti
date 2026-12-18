import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/features/ai/helpers/skill_prompt_builder.dart';
import 'package:lotti/features/ai/state/consts.dart';

// ---------------------------------------------------------------------------
// Top-level generators for SkillPromptBuilder Glados property tests.
// ---------------------------------------------------------------------------

/// Generators for the discrete input space of SkillPromptBuilder.
extension _AnySkillPromptBuilder on glados.Any {
  glados.Generator<SkillType> get skillType =>
      glados.AnyUtils(this).choose(SkillType.values);

  glados.Generator<ContextPolicy> get contextPolicy =>
      glados.AnyUtils(this).choose(ContextPolicy.values);
}

/// Builds an [AiConfigSkill] with all fields set to stable test values except
/// the two variant inputs under test.
AiConfigSkill _makeGladosSkill({
  required SkillType skillType,
  required ContextPolicy contextPolicy,
}) {
  return AiConfigSkill(
    id: 'glados-skill',
    name: 'Glados Skill',
    skillType: skillType,
    requiredInputModalities: const [Modality.audio],
    systemInstructions: 'System.',
    userInstructions: 'User.',
    contextPolicy: contextPolicy,
    createdAt: DateTime(2026),
  );
}

bool _hasUnpairedSurrogate(String value) {
  final codeUnits = value.codeUnits;
  for (var i = 0; i < codeUnits.length; i++) {
    final codeUnit = codeUnits[i];
    if (codeUnit >= 0xD800 && codeUnit <= 0xDBFF) {
      if (i + 1 == codeUnits.length) return true;
      final next = codeUnits[i + 1];
      if (next < 0xDC00 || next > 0xDFFF) return true;
      i++;
    } else if (codeUnit >= 0xDC00 && codeUnit <= 0xDFFF) {
      return true;
    }
  }
  return false;
}

void main() {
  const builder = SkillPromptBuilder();

  AiConfigSkill makeSkill({
    SkillType skillType = SkillType.transcription,
    ContextPolicy contextPolicy = ContextPolicy.none,
    String systemInstructions = 'System instructions here.',
    String userInstructions = 'User instructions here.',
  }) {
    return AiConfigSkill(
      id: 'test-skill',
      name: 'Test Skill',
      skillType: skillType,
      requiredInputModalities: [Modality.audio],
      systemInstructions: systemInstructions,
      userInstructions: userInstructions,
      contextPolicy: contextPolicy,
      createdAt: DateTime(2026),
    );
  }

  group('SkillPromptBuilder', () {
    group('system message', () {
      test('returns skill system instructions as-is for basic skills', () {
        final skill = makeSkill();
        final result = builder.build(skill: skill);

        expect(result.systemMessage, 'System instructions here.');
      });

      test('appends related tasks context for fullTask image analysis', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          taskContext: '{"id": "task-1"}',
        );

        expect(result.systemMessage, contains('System instructions here.'));
        expect(result.systemMessage, contains('RELATED TASKS CONTEXT'));
      });

      test('does not append related tasks context for non-fullTask', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
        );
        final result = builder.build(skill: skill);

        expect(result.systemMessage, isNot(contains('RELATED TASKS CONTEXT')));
      });
    });

    group('user message — transcription', () {
      test('includes speaker identification rules', () {
        final skill = makeSkill();
        final result = builder.build(skill: skill);

        expect(
          result.userMessage,
          contains('SPEAKER IDENTIFICATION RULES'),
        );
      });

      test('includes speech dictionary when provided', () {
        final skill = makeSkill();
        final result = builder.build(
          skill: skill,
          speechDictionary: 'Required spellings: ["macOS", "iPhone"]',
        );

        expect(result.userMessage, contains('macOS'));
        expect(result.userMessage, contains('iPhone'));
      });

      test('omits speech dictionary when empty', () {
        final skill = makeSkill();
        final result = builder.build(skill: skill, speechDictionary: '');

        // Should only have instructions + speaker rules, no dictionary block.
        expect(
          result.userMessage,
          isNot(contains('Required spellings')),
        );
      });

      test('includes task summary for fullTask transcription', () {
        final skill = makeSkill(contextPolicy: ContextPolicy.fullTask);
        final result = builder.build(
          skill: skill,
          currentTaskSummary: 'Working on database migration',
        );

        expect(
          result.userMessage,
          contains('for terminology only'),
        );
        expect(
          result.userMessage,
          contains('Working on database migration'),
        );
      });

      test('includes correction examples when provided', () {
        final skill = makeSkill();
        final result = builder.build(
          skill: skill,
          correctionExamples: '"mac OS" → "macOS"',
        );

        expect(result.userMessage, contains('"mac OS" → "macOS"'));
      });
    });

    group('user message — image analysis', () {
      test('includes URL formatting rules', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(skill: skill);

        expect(result.userMessage, contains('URL FORMATTING RULES'));
      });

      test('prepends language code for non-fullTask', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(skill: skill, languageCode: 'de');

        expect(result.userMessage, startsWith('Language code: de\n'));
      });

      test('does not prepend language code for fullTask', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(skill: skill, languageCode: 'de');

        expect(result.userMessage, isNot(contains('Language code:')));
      });

      test('frames a plain analysis by the event the image was added to', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(
          skill: skill,
          subjectContext: '- Title: Ice garden picnic',
          contextLabel: 'Event',
        );

        expect(result.userMessage, contains('**Event Context:**'));
        expect(
          result.userMessage,
          contains('This image was added to the event below.'),
        );
        expect(result.userMessage, contains('never judge whether it fits'));
        expect(result.userMessage, contains('- Title: Ice garden picnic'));
        // The scene comes before the URL rules and the output contract.
        expect(
          result.userMessage.indexOf('**Event Context:**'),
          lessThan(result.userMessage.indexOf('URL FORMATTING RULES')),
        );
      });

      test('a task-context skill never reads a subject context', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          subjectContext: '- Title: Ice garden picnic',
          contextLabel: 'Event',
        );

        expect(result.userMessage, isNot(contains('**Event Context:**')));
      });

      test('a blank subject context adds no section', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(skill: skill, subjectContext: '  ');

        expect(result.userMessage, isNot(contains('Context:**')));
      });

      test('a plain analysis asks for a caption, not a task verdict', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(skill: skill, requestTieredSummary: true);

        expect(
          result.userMessage,
          contains('ONE plain sentence saying what the image shows'),
        );
        expect(result.userMessage, contains('never a remark about relevance'));
        expect(
          result.userMessage,
          contains('When a language code is given above, write all three'),
        );
        expect(
          result.userMessage,
          isNot(contains('why it matters for the task')),
        );
      });

      test('a task-context analysis keeps the task tiers', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(skill: skill, requestTieredSummary: true);

        expect(result.userMessage, contains('why it matters for the task'));
        expect(
          result.userMessage,
          isNot(contains('ONE plain sentence saying what the image shows')),
        );
      });

      test('includes task context and linked tasks for fullTask', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          taskContext: '{"id": "task-1"}',
          linkedTasks: '{"linked_from": []}',
        );

        expect(result.userMessage, contains('Task Context'));
        expect(result.userMessage, contains('task-1'));
        expect(result.userMessage, contains('Related Tasks'));
      });

      test('does not include speaker identification rules', () {
        final skill = makeSkill(skillType: SkillType.imageAnalysis);
        final result = builder.build(skill: skill);

        expect(
          result.userMessage,
          isNot(contains('SPEAKER IDENTIFICATION RULES')),
        );
      });
    });

    group('user message — prompt generation', () {
      test('includes audio transcript', () {
        final skill = makeSkill(
          skillType: SkillType.promptGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          entryContent: 'I need to fix the login bug',
          taskContext: '{"id": "task-1"}',
        );

        expect(result.userMessage, contains('Entry Notes'));
        expect(
          result.userMessage,
          contains('I need to fix the login bug'),
        );
      });

      test('includes task context for fullTask policy', () {
        final skill = makeSkill(
          skillType: SkillType.promptGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          taskContext: '{"id": "task-1"}',
        );

        expect(result.userMessage, contains('Task Context'));
      });

      test('omits audio transcript when empty', () {
        final skill = makeSkill(
          skillType: SkillType.promptGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(skill: skill, entryContent: '');

        expect(
          result.userMessage,
          isNot(contains('Entry Notes')),
        );
      });
    });

    group('user message — image generation', () {
      test('includes task summary for fullTask', () {
        final skill = makeSkill(
          skillType: SkillType.imageGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          taskContext: '{"id": "task-1"}',
          currentTaskSummary: 'Summary with learnings',
        );

        expect(
          result.userMessage,
          contains('Task Summary (includes learnings and annoyances)'),
        );
        expect(
          result.userMessage,
          contains('Summary with learnings'),
        );
      });

      test('includes audio transcript', () {
        final skill = makeSkill(
          skillType: SkillType.imageGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          entryContent: 'Make it blue and modern',
        );

        expect(
          result.userMessage,
          contains('Make it blue and modern'),
        );
      });

      test('taskSummary image generation builds compact scene prompt', () {
        final skill = makeSkill(
          skillType: SkillType.imageGeneration,
          contextPolicy: ContextPolicy.taskSummary,
          userInstructions: 'Compact Flux cover art.',
        );
        final result = builder.build(
          skill: skill,
          entryContent: '''
Cats in suits in a steampunk laboratory working at a whiteboard with brass machinery and warm workshop lighting.
''',
          taskContext: '{"id": "task-1", "title": "Should not leak"}',
          linkedTasks: '{"linked_from": ["task-2"]}',
          currentTaskSummary: 'Creative planning task with a playful mood.',
        );

        expect(result.userMessage, contains('Compact Flux cover art.'));
        expect(result.userMessage, contains('Scene: Cats in suits'));
        expect(
          result.userMessage,
          contains('Mood and task clues: Creative planning task'),
        );
        expect(result.userMessage, contains('Format: 16:9 wide cover art'));
        expect(result.userMessage, contains('central square-safe area'));
        expect(result.userMessage, contains('1:1 thumbnail crop'));
        expect(result.userMessage, contains('Render this as an image story'));
        expect(result.userMessage, isNot(contains('**Task Context:**')));
        expect(result.userMessage, isNot(contains('**Task Summary:**')));
        expect(result.userMessage, isNot(contains('**Entry Notes:**')));
        expect(result.userMessage, isNot(contains('Should not leak')));
        expect(result.userMessage, isNot(contains('linked_from')));
      });

      test('taskSummary image generation truncates long inputs', () {
        final skill = makeSkill(
          skillType: SkillType.imageGeneration,
          contextPolicy: ContextPolicy.taskSummary,
        );
        final result = builder.build(
          skill: skill,
          entryContent: 'a' * 900,
          currentTaskSummary: 'b' * 650,
        );

        expect(result.userMessage, contains('Scene: ${'a' * 700}...'));
        expect(
          result.userMessage,
          contains('Mood and task clues: ${'b' * 500}...'),
        );
        expect(result.userMessage, isNot(contains('a' * 701)));
        expect(result.userMessage, isNot(contains('b' * 501)));
      });

      test('taskSummary image generation does not split surrogate pairs', () {
        final skill = makeSkill(
          skillType: SkillType.imageGeneration,
          contextPolicy: ContextPolicy.taskSummary,
        );
        final result = builder.build(
          skill: skill,
          entryContent: '${'a' * 699}😀 after boundary',
        );

        final sceneLine = result.userMessage
            .split('\n')
            .firstWhere((line) => line.startsWith('Scene: '));

        expect(sceneLine, 'Scene: ${'a' * 699}...');
        expect(_hasUnpairedSurrogate(sceneLine), false);
      });
    });

    group('user message — taskSummary policy', () {
      test('includes only task summary, not full task JSON', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.taskSummary,
        );
        final result = builder.build(
          skill: skill,
          taskContext: '{"id": "task-1", "title": "Fix bug"}',
          linkedTasks: '{"linked_from": []}',
          currentTaskSummary: 'Working on database migration',
        );

        expect(result.userMessage, contains('Task Summary'));
        expect(
          result.userMessage,
          contains('Working on database migration'),
        );
        // Should NOT include full task JSON or linked tasks.
        expect(result.userMessage, isNot(contains('Task Context')));
        expect(result.userMessage, isNot(contains('Related Tasks')));
      });

      test('omits task summary when empty', () {
        final skill = makeSkill(
          skillType: SkillType.imageAnalysis,
          contextPolicy: ContextPolicy.taskSummary,
        );
        final result = builder.build(
          skill: skill,
          currentTaskSummary: '',
        );

        expect(result.userMessage, isNot(contains('Task Summary')));
      });
    });

    group('user message — pull requests', () {
      test(
        'a coding prompt carries the pull requests after the related tasks',
        () {
          final result = builder.build(
            skill: makeSkill(
              skillType: SkillType.promptGeneration,
              contextPolicy: ContextPolicy.fullTask,
            ),
            taskContext: '{"id": "task-1"}',
            linkedTasks: '{"linked_from": []}',
            entryContent: 'Fix the login flow',
            pullRequests: '### penguin/colony#12 — Waddle faster',
          );

          final message = result.userMessage;
          expect(
            message,
            contains(
              '**Pull Requests:**\n### penguin/colony#12 — Waddle faster',
            ),
          );
          expect(
            message.indexOf('**Pull Requests:**'),
            greaterThan(message.indexOf('**Related Tasks:**')),
          );
          expect(result.systemMessage, isNot(contains('Pull Requests')));
        },
      );

      test('is omitted when absent or empty', () {
        for (final pullRequests in [null, '']) {
          final result = builder.build(
            skill: makeSkill(
              skillType: SkillType.promptGeneration,
              contextPolicy: ContextPolicy.fullTask,
            ),
            taskContext: '{"id": "task-1"}',
            pullRequests: pullRequests,
          );
          expect(result.userMessage, isNot(contains('Pull Requests')));
        }
      });
    });

    group('user message — project', () {
      test(
        "carries the project's state and summary between the category "
        'brief and the task context, as one closed JSON block',
        () {
          const project =
              '{"project": {"status": "ACTIVE"}, '
              '"latestProjectAgentReport": {"tldr": "Colony counted."}}';
          final result = builder.build(
            skill: makeSkill(
              skillType: SkillType.promptGeneration,
              contextPolicy: ContextPolicy.fullTask,
            ),
            taskContext: '{"id": "task-1"}',
            entryContent: 'Fix the login flow',
            categoryKnowledge: 'Flutter app.',
            projectContext: project,
          );

          final message = result.userMessage;
          expect(
            message,
            contains('**Project:**\n```json\n$project\n```'),
          );
          expect(
            message.indexOf('**Project:**'),
            greaterThan(message.indexOf('**Category Knowledge:**')),
          );
          expect(
            message.indexOf('**Project:**'),
            lessThan(message.indexOf('**Task Context:**')),
          );
          expect(result.systemMessage, isNot(contains('Project:')));
        },
      );

      test('is omitted when absent or empty', () {
        for (final project in [null, '']) {
          final result = builder.build(
            skill: makeSkill(
              skillType: SkillType.promptGeneration,
              contextPolicy: ContextPolicy.fullTask,
            ),
            taskContext: '{"id": "task-1"}',
            projectContext: project,
          );
          expect(result.userMessage, isNot(contains('**Project:**')));
        }
      });
    });

    group('user message — category knowledge', () {
      test(
        'fullTask policy leads the task material with the category brief',
        () {
          final skill = makeSkill(
            skillType: SkillType.promptGeneration,
            contextPolicy: ContextPolicy.fullTask,
          );
          final result = builder.build(
            skill: skill,
            taskContext: '{"id": "task-1"}',
            linkedTasks: '{"linked_from": []}',
            entryContent: 'Fix the login flow',
            categoryKnowledge: 'Flutter app.\nRepo at github.com/x.',
          );

          final message = result.userMessage;
          expect(message, contains('**Category Knowledge:**'));
          expect(message, contains('Flutter app.\nRepo at github.com/x.'));
          // The brief frames the JSON that follows, so it comes first.
          expect(
            message.indexOf('**Category Knowledge:**'),
            lessThan(message.indexOf('**Task Context:**')),
          );
          // Never in the system message: it is task material, not skill
          // instruction.
          expect(result.systemMessage, isNot(contains('Category Knowledge')));
        },
      );

      test('is omitted when absent or empty', () {
        final skill = makeSkill(
          skillType: SkillType.promptGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        for (final brief in [null, '']) {
          final result = builder.build(
            skill: skill,
            taskContext: '{"id": "task-1"}',
            categoryKnowledge: brief,
          );
          expect(result.userMessage, isNot(contains('Category Knowledge')));
        }
      });

      test('never reaches transcription or taskSummary-policy prompts', () {
        final transcription = builder.build(
          skill: makeSkill(contextPolicy: ContextPolicy.fullTask),
          currentTaskSummary: 'summary',
          categoryKnowledge: 'Flutter app.',
        );
        final summaryPolicy = builder.build(
          skill: makeSkill(
            skillType: SkillType.audioSummary,
            contextPolicy: ContextPolicy.taskSummary,
          ),
          currentTaskSummary: 'summary',
          categoryKnowledge: 'Flutter app.',
        );
        expect(
          transcription.userMessage,
          isNot(contains('Category Knowledge')),
        );
        expect(
          summaryPolicy.userMessage,
          isNot(contains('Category Knowledge')),
        );
      });
    });

    group('user message — audioSummary', () {
      test(
        'carries the task report and, after the recording, the dictionary',
        () {
          final result = builder.build(
            skill: makeSkill(
              skillType: SkillType.audioSummary,
              contextPolicy: ContextPolicy.fullTask,
            ),
            taskContext: '{"title": "Move the build"}',
            currentTaskSummary: 'The build moves to a cluster this week.',
            entryContent: 'We moved the build to Cuban Eddies.',
            transcriptCorrection: '**Speech Dictionary:**\n- Kubernetes',
          );
          final message = result.userMessage;

          expect(message, contains('**Task Report:**'));
          expect(
            message,
            contains('The build moves to a cluster this week.'),
          );
          // The dictionary follows the transcript it is about.
          expect(
            message.indexOf('**Speech Dictionary:**'),
            greaterThan(message.indexOf('**Entry Notes:**')),
          );
        },
      );

      test(
        'names the subject a recording belongs to in its headings, and with '
        'no context carries only the recording and the dictionary',
        () {
          final skill = makeSkill(
            skillType: SkillType.audioSummary,
            contextPolicy: ContextPolicy.fullTask,
          );
          final goal = builder
              .build(
                skill: skill,
                taskContext: '{"title": "Waddle daily"}',
                currentTaskSummary: 'On track.',
                entryContent: 'Walked two kilometres.',
                contextLabel: 'Goal',
                reportHeading: 'Goal Report',
              )
              .userMessage;
          expect(goal, contains('**Goal Context:**'));
          expect(goal, contains('**Goal Report:**\nOn track.'));
          expect(goal, isNot(contains('Task Context')));
          expect(goal, isNot(contains('Task Report')));

          final bare = builder
              .build(
                skill: skill,
                entryContent: 'Walked two kilometres.',
                transcriptCorrection: '**Speech Dictionary:**\n- Waddle',
              )
              .userMessage;
          expect(bare, isNot(contains('Context:**')));
          expect(bare, isNot(contains('Report:**')));
          expect(bare, contains('**Entry Notes:**\nWalked two kilometres.'));
          expect(bare, contains('- Waddle'));
        },
      );

      test('other skills never carry the correction block', () {
        final result = builder.build(
          skill: makeSkill(
            skillType: SkillType.promptGeneration,
            contextPolicy: ContextPolicy.fullTask,
          ),
          entryContent: 'Notes.',
          transcriptCorrection: '**Speech Dictionary:**\n- Kubernetes',
        );

        expect(result.userMessage, isNot(contains('Speech Dictionary')));
      });
    });

    group('user message — imagePromptGeneration', () {
      test(
        'fullTask policy injects full task JSON + linked tasks (the '
        '"other skills" branch of _appendTaskContext)',
        () {
          final skill = makeSkill(
            skillType: SkillType.imagePromptGeneration,
            contextPolicy: ContextPolicy.fullTask,
          );
          final result = builder.build(
            skill: skill,
            taskContext: '{"id": "task-1", "title": "Fix bug"}',
            linkedTasks: '{"linked_from": ["task-2"]}',
            currentTaskSummary: 'Should not appear as a summary block',
            entryContent: 'Sketch of the fix',
          );

          // imagePromptGeneration is neither transcription nor
          // taskSummary-policy, so it takes the full-JSON branch.
          expect(result.userMessage, contains('**Task Context:**'));
          expect(
            result.userMessage,
            contains('{"id": "task-1", "title": "Fix bug"}'),
          );
          expect(result.userMessage, contains('**Related Tasks:**'));
          expect(
            result.userMessage,
            contains('{"linked_from": ["task-2"]}'),
          );
          expect(result.userMessage, isNot(contains('**Task Summary:**')));
          // Entry content still rides along for this skill type.
          expect(result.userMessage, contains('Sketch of the fix'));
        },
      );

      test('includes audio transcript', () {
        final skill = makeSkill(
          skillType: SkillType.imagePromptGeneration,
          contextPolicy: ContextPolicy.fullTask,
        );
        final result = builder.build(
          skill: skill,
          entryContent: 'Create a sunset scene',
        );

        expect(result.userMessage, contains('Entry Notes'));
        expect(result.userMessage, contains('Create a sunset scene'));
      });
    });

    group('user message — dictionaryOnly policy', () {
      test('includes speech dictionary without task context', () {
        final skill = makeSkill(
          contextPolicy: ContextPolicy.dictionaryOnly,
        );
        final result = builder.build(
          skill: skill,
          speechDictionary: 'Required spellings: ["Flutter"]',
          taskContext: '{"id": "task-1"}',
        );

        expect(result.userMessage, contains('Flutter'));
        expect(
          result.userMessage,
          isNot(contains('Task Context')),
        );
      });
    });

    group('SkillPromptResult', () {
      test('holds both system and user messages', () {
        const result = SkillPromptResult(
          systemMessage: 'system',
          userMessage: 'user',
        );

        expect(result.systemMessage, 'system');
        expect(result.userMessage, 'user');
      });
    });
  });

  // ---------------------------------------------------------------------------
  // Glados property tests — structural invariants for SkillPromptBuilder.build
  // ---------------------------------------------------------------------------

  group('SkillPromptBuilder — Glados structural invariants', () {
    // Property 1: speaker rules appear iff skillType == transcription
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'speaker rules appear exactly when skillType is transcription',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        final result = const SkillPromptBuilder().build(skill: skill);

        if (skillType == SkillType.transcription) {
          expect(
            result.userMessage,
            contains('SPEAKER IDENTIFICATION RULES'),
            reason: 'transcription skill must have speaker rules',
          );
        } else {
          expect(
            result.userMessage,
            isNot(contains('SPEAKER IDENTIFICATION RULES')),
            reason: 'non-transcription skill must not have speaker rules',
          );
        }
      },
      tags: 'glados',
    );

    // Property 2: URL rules appear iff skillType == imageAnalysis
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'URL formatting rules appear exactly when skillType is imageAnalysis',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        final result = const SkillPromptBuilder().build(skill: skill);

        if (skillType == SkillType.imageAnalysis) {
          expect(
            result.userMessage,
            contains('URL FORMATTING RULES'),
            reason: 'imageAnalysis skill must have URL rules',
          );
        } else {
          expect(
            result.userMessage,
            isNot(contains('URL FORMATTING RULES')),
            reason: 'non-imageAnalysis skill must not have URL rules',
          );
        }
      },
      tags: 'glados',
    );

    // Property 3: RELATED TASKS CONTEXT in system message appears exactly for
    // imageAnalysis + fullTask when taskContext is provided.
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'RELATED TASKS CONTEXT in system message iff imageAnalysis + fullTask + taskContext',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        final result = const SkillPromptBuilder().build(
          skill: skill,
          taskContext: '{"id": "t1"}',
        );

        final expectContext =
            skillType == SkillType.imageAnalysis &&
            contextPolicy == ContextPolicy.fullTask;

        if (expectContext) {
          expect(
            result.systemMessage,
            contains('RELATED TASKS CONTEXT'),
            reason:
                'imageAnalysis+fullTask+taskContext must have context block',
          );
        } else {
          expect(
            result.systemMessage,
            isNot(contains('RELATED TASKS CONTEXT')),
            reason:
                'other skill/policy combinations must not have context block',
          );
        }
      },
      tags: 'glados',
    );

    // Property 4: systemMessage always starts with the skill's systemInstructions.
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'systemMessage always begins with skill systemInstructions',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        final result = const SkillPromptBuilder().build(
          skill: skill,
          taskContext: '{"id":"t1"}',
        );

        expect(
          result.systemMessage.startsWith('System.'),
          isTrue,
          reason: 'systemMessage must start with systemInstructions',
        );
      },
      tags: 'glados',
    );

    // Property 5: userMessage always contains skill userInstructions.
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'userMessage always contains the skill userInstructions verbatim',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        final result = const SkillPromptBuilder().build(skill: skill);

        expect(
          result.userMessage,
          contains('User.'),
          reason: 'userMessage must contain userInstructions',
        );
      },
      tags: 'glados',
    );

    // Property 6: non-empty speechDictionary appears in userMessage only for
    // transcription skills or dictionaryOnly policy.
    glados.Glados2(
      glados.any.skillType,
      glados.any.contextPolicy,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'speechDictionary injected iff transcription or dictionaryOnly policy',
      (skillType, contextPolicy) {
        final skill = _makeGladosSkill(
          skillType: skillType,
          contextPolicy: contextPolicy,
        );
        const dict = 'Required spellings: ["macOS"]';
        final result = const SkillPromptBuilder().build(
          skill: skill,
          speechDictionary: dict,
        );

        final shouldInject =
            skillType == SkillType.transcription ||
            contextPolicy == ContextPolicy.dictionaryOnly;

        if (shouldInject) {
          expect(
            result.userMessage,
            contains(dict),
            reason: 'speech dictionary must be injected for this skill/policy',
          );
        } else {
          expect(
            result.userMessage,
            isNot(contains(dict)),
            reason:
                'speech dictionary must not appear for non-transcription, '
                'non-dictionaryOnly combinations',
          );
        }
      },
      tags: 'glados',
    );
  });
}
