// Tool definitions for the event agent.

import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';

/// Tool name constants used by the event agent.
///
/// The event agent reuses the task agent's scope-agnostic narrate/observe
/// contract: `update_report` (oneLiner/tldr/content, and the episode) and `record_observations`.
/// Keeping the names identical means the seeded directives, the strategy, and
/// any shared report rendering all reference the same wire values.
abstract final class EventAgentToolNames {
  static const updateReport = 'update_report';
  static const recordObservations = 'record_observations';
  static const suggestFollowUpTask = 'suggest_follow_up_task';
  static const listPeople = 'list_people';
  static const listEventPeople = 'list_event_people';
  static const suggestPerson = 'suggest_person';
  static const setEventLanguage = 'set_event_language';
  static const suggestNote = 'suggest_note';
  static const suggestEventDuration = 'suggest_event_duration';
}

/// Wire argument name for `set_event_language`.
abstract final class EventAgentLanguageToolArgs {
  static const languageCode = 'languageCode';
}

/// Wire argument name for `suggest_note`.
abstract final class EventAgentNoteToolArgs {
  static const text = 'text';
}

/// Wire argument names for `suggest_event_duration`.
abstract final class EventAgentDurationToolArgs {
  static const startTime = 'startTime';
  static const endTime = 'endTime';
  static const firstDay = 'firstDay';
  static const lastDay = 'lastDay';
  static const dateQuote = 'dateQuote';
  static const startQuote = 'startQuote';
  static const endQuote = 'endQuote';
  static const rationale = 'rationale';

  /// Added when a suggestion is queued — when the recording it quotes a time
  /// from was made; absent when it rests on photos alone. Never sent by the
  /// model.
  static const statedAt = 'statedAt';
}

/// Wire argument names for `list_people` and `suggest_person`.
abstract final class EventAgentPersonToolArgs {
  static const query = 'query';
  static const personId = 'personId';
  static const mention = 'mention';

  /// Added by the strategy when it queues a suggestion — the person's name
  /// as the directory knew it, for the row the user confirms. Never sent by
  /// the model.
  static const personName = 'personName';
}

/// Wire argument names for the event agent's `update_report` call.
abstract final class EventAgentReportToolArgs {
  static const oneLiner = 'oneLiner';
  static const tldr = 'tldr';
  static const content = 'content';
  static const episode = 'episode';

  static const required = <String>[oneLiner, tldr, content];
}

/// All tools available to the Event Agent.
///
/// Narrating (`update_report`, `record_observations`), two reads
/// (`list_people`, `list_event_people`), one immediate write that only fills
/// an empty field
/// (`set_event_language`), and four deferred proposals the user confirms or
/// dismisses (`suggest_follow_up_task`, `suggest_person`, `suggest_note`,
/// `suggest_event_duration`).
/// Rating and cover selection are human-only and are deliberately absent —
/// the event agent has no tool that can touch them.
final eventAgentTools = <AgentToolDefinition>[
  const AgentToolDefinition(
    name: EventAgentToolNames.updateReport,
    description:
        'Publish the updated event recap. You MUST call this tool exactly '
        'once at the end of every wake. Provide a compact one-liner tagline, '
        'a short TLDR, and the full recap as markdown. Follow the structure '
        'in your report directive. Write a warm, readable narrative grounded '
        'in the linked photos, notes, and voice memos — never invent details, '
        'and never comment on the rating or cover photo.',
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentReportToolArgs.oneLiner: {
          'type': 'string',
          'description':
              'A concise event tagline for the event-card subtitle. A short '
              'single sentence or phrase that captures the essence of the '
              'memory.',
        },
        EventAgentReportToolArgs.tldr: {
          'type': 'string',
          'description':
              'A concise 1-2 sentence recap of the event and its most '
              'memorable moment. Shown in the collapsed view, so make it '
              'stand on its own.',
        },
        EventAgentReportToolArgs.content: {
          'type': 'string',
          'description':
              'The full recap as a markdown document. Do not repeat the event '
              'title as a heading or restate the TLDR.',
        },
        EventAgentReportToolArgs.episode: {
          'type': 'string',
          'description': episodeArgDescription,
        },
      },
      'required': EventAgentReportToolArgs.required,
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: EventAgentToolNames.recordObservations,
    description:
        'Record private observations for future wakes. Use this to note '
        'follow-up ideas, patterns, or anything worth remembering across '
        'recaps. These are never shown to the user.',
    parameters: recordObservationsParameters(
      textDescription: 'Observation content.',
    ),
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.listPeople,
    description:
        'List the people the user keeps on their People page: one line per '
        'person with their id, name and nickname, and whether they are '
        'already with this event, already suggested, or dismissed for it. '
        'Call it when a note, voice memo or photo caption names someone, to '
        'see whether that is a person the user keeps. Pass "query" to narrow '
        'the list to names or nicknames containing it.',
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentPersonToolArgs.query: {
          'type': 'string',
          'description':
              'Optional: only people whose name or nickname contains this.',
        },
      },
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.listEventPeople,
    description:
        'List the names of the people already with this event — the people '
        'the user added to it, or confirmed from your suggestions — with the '
        'nickname the user calls each by. Call it before writing about who '
        'was there or proposing a follow-up for someone, so you name only '
        'people who are with the event. It says so when no one is.',
    parameters: {
      'type': 'object',
      'properties': <String, dynamic>{},
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.suggestPerson,
    description:
        'Suggest adding a person the user keeps to this event, because the '
        "event's notes, voice memos or photo captions show they were there. "
        'Use an id from `list_people`. This is a deferred tool — the user '
        'confirms or dismisses it, and only on confirm is the person linked '
        'to the event (and the event put on their timeline). Only suggest '
        'someone the event clearly names as present; never suggest someone '
        'already with the event, already suggested, or dismissed.',
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentPersonToolArgs.personId: {
          'type': 'string',
          'description': "The person's id, exactly as `list_people` gave it.",
        },
        EventAgentPersonToolArgs.mention: {
          'type': 'string',
          'description':
              'The words in the event that name them, quoted briefly.',
        },
      },
      'required': [EventAgentPersonToolArgs.personId],
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.setEventLanguage,
    description:
        "Set the language this event's record is kept in, from its voice "
        'memos. Call it once, when the Event Context says the language is not '
        'set and the event has a voice memo, with the language the memos are '
        'spoken in. The recap, every suggestion, the photo analyses and the '
        'recording summaries are then written in it. Once a language is set '
        "it is the user's to change — the call only reports it.",
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentLanguageToolArgs.languageCode: {
          'type': 'string',
          'description':
              'ISO 639-1 code of the language the voice memos are spoken '
              'in, for example "de" or "en".',
        },
      },
      'required': [EventAgentLanguageToolArgs.languageCode],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.suggestNote,
    description:
        'Propose a note for the event: a few sentences, in the first person '
        'as the user would write them, of what happened — drawn only from '
        "the event's voice memos, photos and notes. This is a deferred tool: "
        'the user reads it and confirms or dismisses it, and only on confirm '
        "is it added to the event's timeline as their note. Suggest one only "
        "when the event has no note of the user's own that already says it; "
        'never more than one per wake, and never invent details.',
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentNoteToolArgs.text: {
          'type': 'string',
          'description':
              'The note itself, plain text, in the event language — what '
              'happened, who was there, where.',
        },
      },
      'required': [EventAgentNoteToolArgs.text],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.suggestFollowUpTask,
    description:
        'Propose a concrete follow-up task the event implies (send a '
        'thank-you, share the album, book the next one). This is a deferred '
        'tool — the task is presented to the user for review and only created '
        'on accept, linked to the event and in its category. Only suggest '
        'follow-ups that are clearly grounded in the event; do not invent '
        'busywork. A follow-up with the title of a task already linked to '
        'the event, one already awaiting the user, or one the user dismissed '
        'is refused.',
    parameters: {
      'type': 'object',
      'properties': {
        'title': {
          'type': 'string',
          'description': 'Short, action-oriented title for the follow-up task.',
        },
        'notes': {
          'type': 'string',
          'description': 'Optional context for what the task involves and why.',
        },
      },
      'required': ['title'],
    },
  ),
  const AgentToolDefinition(
    name: EventAgentToolNames.suggestEventDuration,
    description:
        'Suggest when the event started and ended. This is a deferred tool: '
        'the user confirms or dismisses it, only on confirm does the '
        "event's time change, and they can edit it afterwards. Only when a "
        'voice memo names the day the event took place. Each end rests either '
        'on words of a voice memo that state it (quote them), or on a photo '
        'marked isTimestampFromGps: true. When the evidence is thin or '
        'contradicts itself, do not call it.',
    parameters: {
      'type': 'object',
      'properties': {
        EventAgentDurationToolArgs.startTime: {
          'type': 'string',
          'description': 'Local start, yyyy-MM-ddTHH:mm, without a zone.',
        },
        EventAgentDurationToolArgs.endTime: {
          'type': 'string',
          'description': 'Local end, yyyy-MM-ddTHH:mm, without a zone.',
        },
        EventAgentDurationToolArgs.firstDay: {
          'type': 'string',
          'description':
              'The first day the voice memo names for the event, yyyy-MM-dd.',
        },
        EventAgentDurationToolArgs.lastDay: {
          'type': 'string',
          'description':
              'The last day the voice memo names, yyyy-MM-dd; the same as '
              'firstDay for a one-day event.',
        },
        EventAgentDurationToolArgs.dateQuote: {
          'type': 'string',
          'description':
              'The words of a voice memo that name the day or days, copied '
              'exactly.',
        },
        EventAgentDurationToolArgs.startQuote: {
          'type': 'string',
          'description':
              'The words of a voice memo that state the start, copied '
              'exactly. Leave out when the start comes from a photo.',
        },
        EventAgentDurationToolArgs.endQuote: {
          'type': 'string',
          'description':
              'The words of a voice memo that state the end or the length, '
              'copied exactly. Leave out when the end comes from a photo.',
        },
        EventAgentDurationToolArgs.rationale: {
          'type': 'string',
          'description':
              'One or two short sentences for the user, in the event '
              'language: which recording or photos this rests on, and what '
              'is uncertain.',
        },
      },
      'required': [
        EventAgentDurationToolArgs.startTime,
        EventAgentDurationToolArgs.endTime,
        EventAgentDurationToolArgs.firstDay,
        EventAgentDurationToolArgs.lastDay,
        EventAgentDurationToolArgs.dateQuote,
        EventAgentDurationToolArgs.rationale,
      ],
      'additionalProperties': false,
    },
  ),
];

/// Event agent tools whose mutations require user confirmation before being
/// applied (surfaced as accept/reject suggestions).
const eventDeferredTools = <String>{
  EventAgentToolNames.suggestFollowUpTask,
  EventAgentToolNames.suggestPerson,
  EventAgentToolNames.suggestNote,
  EventAgentToolNames.suggestEventDuration,
};
