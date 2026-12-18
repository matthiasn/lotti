import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/features/ai/state/consts.dart';

/// Assembles final system/user messages from an [AiConfigSkill]'s prose
/// instructions plus runtime context.
///
/// Users never see or edit placeholders — this is the only place they exist.
/// The builder injects them based on `skillType` + `contextPolicy`.
///
/// Context parameters are all optional strings that callers resolve from
/// repositories before calling [build]. This keeps the builder a pure
/// text-assembly layer with no I/O.
class SkillPromptBuilder {
  const new();

  /// Builds the final system and user messages for a skill invocation.
  ///
  /// Returns a [SkillPromptResult] containing both messages ready for the
  /// inference provider.
  ///
  /// [entryContent] is the user-supplied input text for the skill — either
  /// the latest audio transcript (for `JournalAudio` sources) or the typed
  /// note body (for `JournalEntry` sources). Source-agnostic by design.
  /// [requestTieredSummary] appends the instruction to publish through the
  /// `publish_entry_summary` tool instead of answering in prose. Only the
  /// caller knows whether the resolved model can call tools at all, so this
  /// is a parameter rather than a property of the skill: the same image
  /// analysis skill runs both ways depending on the model behind it.
  /// [transcriptCorrection] is the speech dictionary block an audio summary
  /// corrects its transcript against (`recordingCorrectionPrompt`), placed
  /// right after the transcript it is about.
  /// [contextLabel] names what [taskContext] describes and [reportHeading]
  /// the heading an audio summary's [currentTaskSummary] goes under: a
  /// recording is framed by its task, or by the person, goal, project or
  /// event it belongs to.
  /// [subjectContext] is what an image analysis outside a task reads about
  /// the thing the image was added to — an event's title, time and note —
  /// under a `**{contextLabel} Context:**` heading. A task-context skill
  /// reads its task through [taskContext] instead.
  SkillPromptResult build({
    required AiConfigSkill skill,
    String? speechDictionary,
    String? taskContext,
    String? linkedTasks,
    String? currentTaskSummary,
    String? entryContent,
    String? languageCode,
    String? correctionExamples,
    bool requestTieredSummary = false,
    String? categoryKnowledge,
    String? pullRequests,
    String? projectContext,
    String? transcriptCorrection,
    String contextLabel = 'Task',
    String reportHeading = 'Task Report',
    String? subjectContext,
  }) {
    final systemMessage = _buildSystemMessage(
      skill: skill,
      taskContext: taskContext,
      linkedTasks: linkedTasks,
    );

    final userMessage = _buildUserMessage(
      skill: skill,
      speechDictionary: speechDictionary,
      taskContext: taskContext,
      linkedTasks: linkedTasks,
      currentTaskSummary: currentTaskSummary,
      entryContent: entryContent,
      languageCode: languageCode,
      correctionExamples: correctionExamples,
      requestTieredSummary: requestTieredSummary,
      categoryKnowledge: categoryKnowledge,
      pullRequests: pullRequests,
      projectContext: projectContext,
      transcriptCorrection: transcriptCorrection,
      contextLabel: contextLabel,
      reportHeading: reportHeading,
      subjectContext: subjectContext,
    );

    return SkillPromptResult(
      systemMessage: systemMessage,
      userMessage: userMessage,
    );
  }

  String _buildSystemMessage({
    required AiConfigSkill skill,
    String? taskContext,
    String? linkedTasks,
  }) {
    final buffer = StringBuffer(skill.systemInstructions);

    // For fullTask context, add task context to system message for
    // image analysis (task context) variant.
    if (skill.contextPolicy == ContextPolicy.fullTask &&
        skill.skillType == SkillType.imageAnalysis &&
        taskContext != null) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('RELATED TASKS CONTEXT:')
        ..writeln(
          'You may receive a `linked_tasks` object containing related '
          'parent/child tasks.',
        )
        ..writeln(
          'Use this context to better understand what the image might be '
          'showing in relation to the broader project.',
        );
    }

    return buffer.toString();
  }

  String _buildUserMessage({
    required AiConfigSkill skill,
    String? speechDictionary,
    String? taskContext,
    String? linkedTasks,
    String? currentTaskSummary,
    String? entryContent,
    String? languageCode,
    String? correctionExamples,
    bool requestTieredSummary = false,
    String? categoryKnowledge,
    String? pullRequests,
    String? projectContext,
    String? transcriptCorrection,
    String contextLabel = 'Task',
    String reportHeading = 'Task Report',
    String? subjectContext,
  }) {
    final buffer = StringBuffer();
    final compactCoverArtPrompt = _usesCompactCoverArtPrompt(skill);
    final plainImageAnalysis =
        skill.skillType == SkillType.imageAnalysis &&
        skill.contextPolicy != ContextPolicy.fullTask;

    // Add language code for image analysis (no task context) variant: the
    // skill's instructions read it from the top of the message.
    if (plainImageAnalysis && languageCode != null && languageCode.isNotEmpty) {
      buffer
        ..writeln('Language code: $languageCode')
        ..writeln();
    }

    // Write the skill's user instructions.
    buffer.write(skill.userInstructions);

    // Inject speaker identification rules for transcription skills.
    if (skill.skillType == SkillType.transcription) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln(_speakerIdentificationRules);
    }

    // Inject speech dictionary for transcription skills or dictionaryOnly.
    if (skill.skillType == SkillType.transcription ||
        skill.contextPolicy == ContextPolicy.dictionaryOnly) {
      if (speechDictionary != null && speechDictionary.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln()
          ..writeln(speechDictionary);
      }
    }

    if (compactCoverArtPrompt) {
      _appendCompactCoverArtPrompt(
        buffer,
        entryContent: entryContent,
        currentTaskSummary: currentTaskSummary,
      );
    }

    // Inject task context for fullTask and taskSummary policies.
    if (!compactCoverArtPrompt &&
        (skill.contextPolicy == ContextPolicy.fullTask ||
            skill.contextPolicy == ContextPolicy.taskSummary)) {
      _appendTaskContext(
        buffer,
        skill: skill,
        taskContext: taskContext,
        linkedTasks: linkedTasks,
        currentTaskSummary: currentTaskSummary,
        categoryKnowledge: categoryKnowledge,
        pullRequests: pullRequests,
        projectContext: projectContext,
        contextLabel: contextLabel,
        reportHeading: reportHeading,
      );
    }

    // Inject the user's entry content (audio transcript or text note) for
    // skills that consume the entry as their main input.
    if (!compactCoverArtPrompt &&
        (skill.skillType == SkillType.promptGeneration ||
            skill.skillType == SkillType.imagePromptGeneration ||
            skill.skillType == SkillType.imageGeneration ||
            skill.skillType == SkillType.audioSummary)) {
      if (entryContent != null && entryContent.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln()
          ..writeln('**Entry Notes:**')
          ..writeln(entryContent);
      }
    }

    if (skill.skillType == SkillType.audioSummary &&
        transcriptCorrection != null &&
        transcriptCorrection.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(transcriptCorrection);
    }

    // What the image was added to, for an analysis outside a task: read as
    // the scene's setting, never as something the image must be relevant to.
    if (plainImageAnalysis &&
        subjectContext != null &&
        subjectContext.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('**$contextLabel Context:**')
        ..writeln(
          'This image was added to the ${contextLabel.toLowerCase()} below. '
          'Use it to read the scene — who might be there, what is happening, '
          'where — but describe what the image shows, and never judge '
          'whether it fits.',
        )
        ..writeln(subjectContext.trim());
    }

    // Inject URL formatting rules for image analysis skills.
    if (skill.skillType == SkillType.imageAnalysis) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln(_urlFormattingRules);
    }

    // Ask for the three tiers through the tool. Appended last so it is the
    // final instruction the model reads, and only when the caller has
    // actually attached the tool — otherwise it would tell a model with no
    // tools to call one.
    if (requestTieredSummary) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln(
          plainImageAnalysis ? _imageTieredSummaryRules : _tieredSummaryRules,
        );
    }

    // Inject correction examples for transcription skills.
    if (skill.skillType == SkillType.transcription &&
        correctionExamples != null &&
        correctionExamples.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln(correctionExamples);
    }

    return buffer.toString();
  }

  bool _usesCompactCoverArtPrompt(AiConfigSkill skill) {
    return skill.skillType == SkillType.imageGeneration &&
        skill.contextPolicy == ContextPolicy.taskSummary;
  }

  void _appendCompactCoverArtPrompt(
    StringBuffer buffer, {
    String? entryContent,
    String? currentTaskSummary,
  }) {
    final scene = _compactPromptText(entryContent);
    final mood = _compactPromptText(
      currentTaskSummary,
      maxLength: _maxCompactSummaryChars,
    );

    if (scene == null && mood == null) return;

    buffer
      ..writeln()
      ..writeln();

    if (scene != null) {
      buffer.writeln('Scene: $scene');
    }
    if (mood != null) {
      buffer.writeln('Mood and task clues: $mood');
    }
    buffer
      ..writeln(
        'Format: 16:9 wide cover art. Keep the primary subject and main action '
        'inside the central square-safe area, away from the top edge, so the '
        'image still reads after a 1:1 thumbnail crop.',
      )
      ..writeln(
        'Render this as an image story only: no readable text, captions, UI, '
        'diagrams, logos, or watermark.',
      );
  }

  String? _compactPromptText(
    String? value, {
    int maxLength = _maxCompactSceneChars,
  }) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final bounded = _safeUtf16Prefix(
      trimmed,
      maxLength * _compactPromptNormalizationLookaheadFactor,
    );
    final normalized = bounded.replaceAll(_compactPromptWhitespacePattern, ' ');
    if (normalized.length <= maxLength) return normalized;

    return '${_safeUtf16Prefix(normalized, maxLength).trimRight()}...';
  }

  String _safeUtf16Prefix(String value, int maxLength) {
    if (value.length <= maxLength) return value;

    var end = maxLength;
    if (end > 0 && _isUtf16LeadSurrogate(value.codeUnitAt(end - 1))) {
      end--;
    }
    return value.substring(0, end);
  }

  bool _isUtf16LeadSurrogate(int codeUnit) {
    return codeUnit >= 0xD800 && codeUnit <= 0xDBFF;
  }

  void _appendTaskContext(
    StringBuffer buffer, {
    required AiConfigSkill skill,
    String? taskContext,
    String? linkedTasks,
    String? currentTaskSummary,
    String? categoryKnowledge,
    String? pullRequests,
    String? projectContext,
    String contextLabel = 'Task',
    String reportHeading = 'Task Report',
  }) {
    // For transcription with task context, inject as terminology reference.
    if (skill.skillType == SkillType.transcription) {
      if (currentTaskSummary != null && currentTaskSummary.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln()
          ..writeln(
            '**Task context (for terminology only, do NOT include in '
            'output):**',
          )
          ..writeln(currentTaskSummary);
      }
      return;
    }

    // taskSummary policy: inject only the current task summary, not the
    // full task JSON or linked tasks.
    if (skill.contextPolicy == ContextPolicy.taskSummary) {
      if (currentTaskSummary != null && currentTaskSummary.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln()
          ..writeln('**Task Summary:**')
          ..writeln(currentTaskSummary);
      }
      return;
    }

    // The user's own brief about the task's category leads the task
    // material: it frames how the JSON below should be read.
    if (categoryKnowledge != null && categoryKnowledge.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('**Category Knowledge:**')
        ..writeln(categoryKnowledge);
    }

    // The task's project — its state and its agent's latest summary — frames
    // the task as the category brief does.
    if (projectContext != null && projectContext.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('**Project:**')
        ..writeln('```json')
        ..writeln(projectContext)
        ..writeln('```');
    }

    // For other skills, inject full task JSON + linked tasks.
    if (taskContext != null && taskContext.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('**$contextLabel Context:**')
        ..writeln('```json')
        ..writeln(taskContext)
        ..writeln('```');
    }

    if (linkedTasks != null && linkedTasks.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('**Related Tasks:**')
        ..writeln('```json')
        ..writeln(linkedTasks)
        ..writeln('```');
    }

    // The task's pull requests, refreshed for this prompt: what is already
    // done, so the prompt asks for what remains and names any mismatch.
    if (pullRequests != null && pullRequests.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('**Pull Requests:**')
        ..writeln(pullRequests);
    }

    // An audio summary reads its subject without the subject's log, so the
    // subject agent's report is what tells it what the subject is about.
    if (skill.skillType == SkillType.audioSummary &&
        currentTaskSummary != null &&
        currentTaskSummary.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('**$reportHeading:**')
        ..writeln(currentTaskSummary);
    }

    // For image generation, inject current task summary.
    if (skill.skillType == SkillType.imageGeneration &&
        currentTaskSummary != null &&
        currentTaskSummary.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('**Task Summary (includes learnings and annoyances):**')
        ..writeln(currentTaskSummary);
    }
  }
}

/// The result of building a skill prompt, containing both system and user
/// messages ready for the inference provider.
class SkillPromptResult {
  const new({
    required this.systemMessage,
    required this.userMessage,
  });

  final String systemMessage;
  final String userMessage;
}

/// Speaker identification rules injected into transcription skill prompts.
const _speakerIdentificationRules = '''
SPEAKER IDENTIFICATION RULES (CRITICAL):
- If there is only ONE speaker, do NOT use any speaker labels. Just output the text directly.
- If there are MULTIPLE speakers (2 or more distinct voices), label them as "Speaker 1:", "Speaker 2:", etc.
- NEVER assume or guess speaker identities or names.
- NEVER use names from the dictionary or context to identify speakers.
- You do NOT know who is speaking - only that different voices exist.
- Use ONLY generic numbered labels (e.g., "Speaker 1:", "Speaker 2:", etc.) for speaker changes.''';

/// Instruction appended when the caller attaches `publish_entry_summary` and
/// pins the model to it, so the analysis comes back as typed tiers rather
/// than prose the reader has to skim.
const _tieredSummaryRules = '''
OUTPUT — PUBLISH THROUGH THE TOOL:
Do NOT answer in prose. Call the `publish_entry_summary` tool exactly once, with all three arguments:
- `oneLiner`: ONE plain sentence naming what this is, specific enough to identify it in a list. This becomes the entry's collapsed label, so it must be neutral and descriptive — no jokes, no editorialising, no leading label.
- `tldr`: one to three sentences covering what matters here and why it matters for the task.
- `summary`: the full analysis, as markdown, following every instruction above.
Any tone or humour the instructions above call for belongs in `summary`, never in `oneLiner`.''';

/// The three tiers for an image analysed outside a task. The one-liner is the
/// photo's caption wherever it is shown — under an event's timeline photo,
/// on the collapsed image row — so it says what the picture shows, not what
/// it means for a task the image has nothing to do with.
const _imageTieredSummaryRules = '''
OUTPUT — PUBLISH THROUGH THE TOOL:
Do NOT answer in prose. Call the `publish_entry_summary` tool exactly once, with all three arguments:
- `oneLiner`: ONE plain sentence saying what the image shows — who or what is in it, what is happening and where, as far as the image tells. It captions the photo on its own, so make it specific ("Three friends toasting on a rooftop at dusk"), never generic ("A photo of people"), and never a remark about relevance. No leading label.
- `tldr`: one to three sentences on what the image shows and what stands out in it.
- `summary`: the full analysis, as markdown, following every instruction above.
When a language code is given above, write all three in that language.''';

/// URL formatting rules injected into image analysis skill prompts.
const _urlFormattingRules = '''
URL FORMATTING RULES:
- Any URL found in the image (e.g., in a browser address bar) MUST be formatted as a Markdown link: [Link Title](URL)
- If the visible URL lacks a protocol (e.g., "github.com/pulls"), prepend https:// — always assume HTTPS unless http:// is explicitly visible.''';

const _maxCompactSceneChars = 700;
const _maxCompactSummaryChars = 500;
const _compactPromptNormalizationLookaheadFactor = 2;
final _compactPromptWhitespacePattern = RegExp(r'\s+');
