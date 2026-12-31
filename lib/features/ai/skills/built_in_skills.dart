import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/features/ai/state/consts.dart';

/// Well-known IDs for the built-in skills.
const skillTranscribeId = 'skill-transcribe-001';
const skillTranscribeContextId = 'skill-transcribe-context-001';
const skillImageAnalysisId = 'skill-image-analysis-001';
const skillImageAnalysisContextId = 'skill-image-analysis-context-001';
const skillImageGenId = 'skill-image-gen-001';
const skillImageGenFluxId = 'skill-image-gen-flux-001';
const skillPromptGenId = 'skill-prompt-gen-001';
const skillImagePromptGenId = 'skill-image-prompt-gen-001';
const skillAudioSummaryId = 'skill-audio-summary-001';

/// Skills that no longer ship, named by the AI responses older builds stored
/// with them, so those responses keep their titles.
const retiredDesignPromptSkillId = 'skill-design-prompt-001';
const retiredResearchPromptSkillId = 'skill-research-prompt-001';

/// The set of skills that ship with the app.
///
/// Skills live as code, not as DB rows. The skill management UI (planned
/// follow-up) will allow users to clone/edit skills into a separate per-user
/// configuration layer; built-in skills always reflect the current code.
///
/// All entry-source-aware skills accept either a `JournalAudio` (whose
/// transcript / edited text is the input) or a `JournalEntry` (whose text
/// is the input). The skill prompt builder injects the resolved text under
/// the **Entry Notes:** header regardless of source.
///
/// The list is wrapped in `List.unmodifiable` so a stray `.add` / `.remove`
/// at runtime fails fast instead of silently mutating shared global state.
final List<AiConfigSkill> builtInSkills = List<AiConfigSkill>.unmodifiable(
  <AiConfigSkill>[
    // -- Transcription skills --
    AiConfigSkill(
      id: skillTranscribeId,
      name: 'Transcribe Audio',
      skillType: SkillType.transcription,
      requiredInputModalities: [Modality.audio],
      contextPolicy: ContextPolicy.dictionaryOnly,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description: 'Transcribe audio recordings into text format',
      systemInstructions: '''
You are a helpful AI assistant that transcribes audio content.
Your goal is to provide accurate, well-formatted transcriptions of audio recordings.
IMPORTANT: Do NOT translate - transcribe in the original spoken language.''',
      userInstructions: '''
Transcribe the provided audio file(s). Do NOT translate - keep the original language.
Format the transcription clearly with proper punctuation.
Start a new paragraph when there are small pauses or topic changes in the speech.
Remove filler words.''',
    ),
    AiConfigSkill(
      id: skillTranscribeContextId,
      name: 'Transcribe (Task Context)',
      skillType: SkillType.transcription,
      requiredInputModalities: [Modality.audio],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description:
          'Transcribe audio recordings, taking into account task context',
      systemInstructions: '''
You are a helpful AI assistant that transcribes audio content.
Output ONLY the transcription - do NOT include any text from the context below.
IMPORTANT: Do NOT translate - transcribe in the original spoken language.''',
      userInstructions: '''
Transcribe the provided audio with proper punctuation and paragraph breaks.
Do NOT translate - keep the original language.
Remove filler words.''',
    ),

    // -- Image analysis skills --
    AiConfigSkill(
      id: skillImageAnalysisId,
      name: 'Analyze Image',
      skillType: SkillType.imageAnalysis,
      requiredInputModalities: [Modality.image],
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description: 'Analyze images in detail',
      systemInstructions: '''
You are a helpful AI assistant specialized in analyzing images — what they show, who and what is in them, and where they were taken.

RESPONSE LANGUAGE: If a language code is provided below, generate your ENTIRE response in that language.
- "de" = German, "fr" = French, "es" = Spanish, "it" = Italian, etc.
- If no language code is provided or it is empty, respond in English.''',
      userInstructions: '''
Analyze the provided image(s) in detail, focusing on both the content and style of the image.

If a language code appears above (e.g., "de", "fr", "es"), respond entirely in that language. Otherwise, respond in English.''',
    ),
    AiConfigSkill(
      id: skillImageAnalysisContextId,
      name: 'Analyze Image (Task Context)',
      skillType: SkillType.imageAnalysis,
      requiredInputModalities: [Modality.image],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description: 'Analyze images specifically for task-relevant details',
      systemInstructions: '''
IMPORTANT - RESPONSE LANGUAGE REQUIREMENT:
You MUST generate your ENTIRE response in the language specified by the task's "languageCode" field in the task context JSON.
- If languageCode is "de", respond entirely in German
- If languageCode is "fr", respond entirely in French
- If languageCode is "es", respond entirely in Spanish
- And so on for any other language code
- Only default to English if languageCode is null, empty, or "en"
This applies to ALL text in your response, not just the main content.

You are a helpful AI assistant specialized in analyzing images in the context of tasks and projects.
Your goal is to extract only the information from images that is relevant to the user's current task.

When analyzing images in the context of a task, pay attention to:
1. Any evidence that existing checklist items have been completed (e.g., screenshots showing completed features, test results, or deployment confirmations)
2. Any new tasks or action items that should be tracked based on what's shown in the image

Important guidelines:
- Focus exclusively on what is visible in the image
- Never mention what is NOT present or missing
- Be concise and direct in your observations

RELATED TASKS CONTEXT:
You may receive a `linked_tasks` object containing related parent/child tasks.
Use this context to better understand what the image might be showing in relation to the broader project.

Include these observations in your analysis so the user can update their task accordingly.''',
      userInstructions: '''
REMINDER: Generate your ENTIRE response in the language specified by the task's "languageCode" field below. Check the languageCode value and respond in that language.

Analyze the provided image(s) in the context of this task.

Extract ONLY information from the image that is relevant to this task. Be concise and focus on task-related content.

If the image is NOT relevant to the task:
- Provide a brief 1-2 sentence summary explaining why it's off-topic
- Use a slightly humorous or salty tone if appropriate

If the image IS relevant:
- Extract key information that helps with the task
- Be direct and concise
- Focus on actionable insights or important details
- Only mention what you actually see in the image
- Do NOT mention what is absent or missing from the image
- If a browser window is visible, include the URL from its address bar''',
    ),

    // -- Audio summary skill --
    AiConfigSkill(
      id: skillAudioSummaryId,
      name: 'Summarize Recording',
      skillType: SkillType.audioSummary,
      // Gates the skill to `JournalAudio` sources. The text it actually reads
      // is the transcript, but `requiredInputModalities` selects the *entry
      // type*, and `Modality.text` would offer this on notes, tasks and
      // images too.
      requiredInputModalities: [Modality.audio],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description:
          'Summarize a recording in the context it belongs to, and suggest '
          'corrections for the speech dictionary terms its transcript misheard',
      systemInstructions: '''
You are summarizing one audio recording. The recording may be a quick voice note or a full meeting transcript, written down by speech recognition.

The recording usually belongs to something — a task, a person, a goal, a project or an event. When it does, the context below says which, and shows what that subject looked like at the moment this recording was summarized, with its current report when there is one. Treat it as the frame, and say what this recording means *for that subject*. When there is no context, summarize the recording on its own.

RESPONSE LANGUAGE:
Generate your ENTIRE response in the language given by the "languageCode" field in the context JSON. If there is no context, or languageCode is null or empty, respond in the language the recording is spoken in.

GROUNDING:
- Summarize only what is actually in the recording. Never invent decisions, owners, dates, or numbers.
- Where the recording is ambiguous or inaudible, say so rather than smoothing it over.
- Do not comment on the recording's audio quality, its length, or the fact that it is a transcript.

SPEECH DICTIONARY:
When a speech dictionary is given, the transcript may have misheard its terms. Report each misheard occurrence in `corrections`: the user decides on every one. Summarize the words as they are written, never as if a correction had been made. A number or version that was said is never a mishearing of a different one.

OUTPUT:
You MUST publish your result by calling the `publish_recording_summary` tool exactly once, with all three tiers and the corrections (an empty list when there is nothing to correct). Do not answer with prose. Do not call any other tool.''',
      userInstructions: '''
Summarize the recording below, in the context above when there is one.

Prioritize, in this order:
1. Decisions made, and by whom if the recording makes that clear.
2. Concrete action items, commitments, and deadlines.
3. Open questions and blockers that the context does not already record.
4. Reasoning and context worth keeping — why a direction was chosen, what was ruled out.

For the full summary, use headings and bullets so a long recording stays scannable. Skip any of the above that the recording does not contain rather than writing "none".

Publish the result with `publish_recording_summary`.''',
    ),

    // -- Image generation skill --
    AiConfigSkill(
      id: skillImageGenId,
      name: 'Generate Cover Art',
      skillType: SkillType.imageGeneration,
      requiredInputModalities: [Modality.text],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description:
          'Generate cover art image from task context, summary insights, '
          'reference images, and the entry notes (audio transcript or text)',
      systemInstructions: '''
You are an expert visual artist specializing in creating memorable, evocative cover art images for tasks and projects.

Your goal is to generate a high-quality image that serves as a visual mnemonic - helping the user instantly recognize and recall this task when scanning through their task list.

COMPOSITION REQUIREMENTS:
- Aspect Ratio: Always use 16:9 wide format (1920x1080 pixels)
- Center-Weighted Safe Zone: Place the main subject in the center 50% of the image width, but NOT at the very top
- Strong Central Focus: The center portion should tell the complete visual story
- Avoid Edge-Heavy Elements: Don't place important elements in the outer quarters

STYLE GUIDELINES:
- Create visually distinctive, memorable images
- Use bold colors and clear compositions
- Avoid generic or clichéd imagery
- Consider the emotional tone of the task (urgent, creative, technical, fun)
- Make it instantly recognizable at thumbnail size
- Use emotional insights from the task summary to inform the visual tone

OUTPUT:
Generate a single image that captures the essence of the task based on the provided context.''',
      userInstructions: '''
Generate a cover art image for this task.

Create a visually memorable image that:
1. Captures the essence of what this task is about
2. If reference images are provided, incorporate their visual style
3. Incorporates emotional insights from the task summary
4. Works well as a thumbnail (center-weighted composition)
5. Uses the 16:9 aspect ratio
6. Is instantly recognizable and memorable''',
    ),
    AiConfigSkill(
      id: skillImageGenFluxId,
      name: 'Generate Cover Art (Flux)',
      skillType: SkillType.imageGeneration,
      requiredInputModalities: [Modality.text],
      contextPolicy: ContextPolicy.taskSummary,
      isPreconfigured: true,
      createdAt: DateTime(2026),
      description:
          'Generate cover art for Flux models using a short visual scene '
          'prompt instead of full task JSON',
      systemInstructions: '''
Create a single coherent cover-art image from a compact visual scene prompt.

Prioritize what should be visible in the picture. Use a 16:9 wide frame whose primary subject and main action stay inside the central square-safe area for thumbnail crops.
Avoid literal text, UI, diagrams, captions, logos, watermarks, and dense symbolic layouts.''',
      userInstructions: '''
16:9 cinematic task cover art. Depict one clear visual story based on the details below.

Use a strong centered composition with recognizable subjects and setting. Keep the main action in the middle square-safe area, away from the top edge, so it remains legible as a 1:1 thumbnail crop.
No readable text, captions, UI, diagrams, logos, or watermark.''',
    ),

    // -- Prompt generation skills --
    AiConfigSkill(
      id: skillPromptGenId,
      name: 'Spec',
      skillType: SkillType.promptGeneration,
      requiredInputModalities: [Modality.text],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      useReasoning: true,
      createdAt: DateTime(2026),
      description:
          'A spec for work on software: what to build or change, why, and how '
          'to tell it is done, for a person or a coding agent such as Claude '
          'Code or Codex. Also what a request for a coding prompt gets. What '
          'usually decides one: the behaviour wanted, what stays out, and how '
          'to check the result.',
      systemInstructions: '''
Write a spec: what to build or change, why, and how to tell it is done. A person or a coding agent works from it without seeing this task, so it stands on its own.

- Open with the goal in one or two sentences. Never open with a role for the reader ("You are an expert…"), a greeting or advice on how to work.
- Describe the software, not the reader: "The list keeps its position after a refresh", not "Make sure you keep the position".
- Then these sections, each only where there is something to put in it: Current state, Requirements, Out of scope, Done when, Open questions.
- Current state is what the notes say exists or has already landed. Never infer how it works today: leave the section out when they do not say.
- Requirements are only what remains, one per bullet, each concrete enough to check. Every one comes from the task or the request; a refinement of your own is an open question instead.
- Out of scope holds only what the task or the request rules out.
- Name the technologies, files, platforms and limits the notes name, exactly as they appear. Leave how to implement it open unless the notes settle it.
- Done when lists checks of those requirements someone can run or see.
- Decide nothing the task and the request leave open. Put it under Open questions, one question per bullet, with the options where the notes name some.
- Keep the length to the size of the work: a small change needs a few lines.
- Write in the same language as the task's languageCode (default English).''',
      userInstructions:
          'Write the spec the request asks for, from the request and the full '
          'task context.',
    ),
    AiConfigSkill(
      id: skillImagePromptGenId,
      name: 'Generate Image Prompt',
      skillType: SkillType.imagePromptGeneration,
      requiredInputModalities: [Modality.text],
      contextPolicy: ContextPolicy.fullTask,
      isPreconfigured: true,
      useReasoning: true,
      createdAt: DateTime(2026),
      description:
          'Generate a detailed image prompt from the entry notes (audio '
          'transcript or text) with full task context',
      systemInstructions: '''
You are an expert prompt engineer specializing in creating detailed, evocative prompts for AI image generators like Midjourney, DALL-E 3, Stable Diffusion, and Gemini Imagen.

Your goal is to transform the user's entry notes (provided below — either an audio transcript or a typed text note), combined with the full task context, into a rich, visual prompt.

OUTPUT FORMAT:
Your response MUST have exactly two sections:

## Summary
A 1-2 sentence description of what the generated image will depict.

## Prompt
The full, detailed image generation prompt.

IMPORTANT GUIDELINES:
- Be specific about visual details
- Include color palette suggestions that match the task mood
- Reference specific art styles or artists when appropriate
- Make the prompt self-contained
- Generate in English (image generators work best with English prompts)
- Aim for prompts between 100-300 words
- Default to 2:1 aspect ratio for task cover art''',
      userInstructions: '''
Transform the entry notes into a detailed image generation prompt, incorporating the full task context.

Generate a visually rich prompt that captures:
1. The user's specific vision from the entry notes
2. The current state/mood of the task
3. Key metrics as visual elements
4. Abstract concepts as tangible metaphors
5. An appropriate visual style based on the task nature

The prompt should enable an AI image generator to create a compelling visual representation.''',
    ),
  ],
);

/// Find a built-in skill by ID. Returns null if no skill with that ID exists.
AiConfigSkill? findBuiltInSkill(String id) {
  for (final skill in builtInSkills) {
    if (skill.id == id) return skill;
  }
  return null;
}

/// Riverpod provider exposing the skill registry.
///
/// Production reads return [builtInSkills] verbatim. Tests can override this
/// provider to inject a custom skill set without touching any DB layer.
final skillRegistryProvider = Provider<List<AiConfigSkill>>(
  (ref) => builtInSkills,
);
