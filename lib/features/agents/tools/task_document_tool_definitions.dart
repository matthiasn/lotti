import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/tool_result_pager.dart';

/// Tools for the markdown documents a task holds (ADR 0167).
///
/// The wake lists the task's documents by id and title only. The agent reads
/// one in full on request, and writes a new version of it only when the user
/// asked for it; the version is the document's text at once, and every
/// earlier version stays in its history. A new document is only ever
/// proposed: the user reviews it on its card and starts the writing
/// (ADR 0189).
const taskDocumentTools = <AgentToolDefinition>[
  AgentToolDefinition(
    name: TaskAgentToolNames.readDocument,
    description:
        'Read-only. Return the full markdown of the version a document of '
        'this task shows, by the id the Documents section lists. Read a '
        'document before writing a new version of it, so the new version '
        'keeps what the user did not ask to change. Changes nothing.',
    parameters: {
      'type': 'object',
      'properties': {
        'cursor': continuationParameter,
        'documentId': {
          'type': 'string',
          'description': 'The document id, as listed in the Documents section.',
        },
      },
      'required': ['documentId'],
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: TaskAgentToolNames.writeDocumentVersion,
    description:
        'Write the full text of a new version of a document this task '
        'holds, as markdown. Only when the user asked for changes to it, in '
        'a voice note, a note or a chat message — never because new '
        'material arrived. It becomes the document at once, with no '
        'confirmation; earlier versions stay in its history. Write the '
        'whole document, not a diff. It never creates a document: for a new '
        'one, call ${TaskAgentToolNames.proposeDocument}.',
    parameters: {
      'type': 'object',
      'properties': {
        'documentId': {
          'type': 'string',
          'description':
              'The document to revise, as listed in the Documents section.',
        },
        'markdown': {
          'type': 'string',
          'description':
              'The complete text of the version, in markdown, in '
              'the language the user asked in.',
        },
        'changeSummary': {
          'type': 'string',
          'description':
              'One sentence, in the language of the document, on what is '
              'different now, said as the result: "Rows are now sorted by '
              'name only." Never that something was updated, done or decided.',
        },
      },
      'required': ['documentId', 'markdown', 'changeSummary'],
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: TaskAgentToolNames.proposeDocument,
    description:
        'Propose a new document the user asked for. Every new document is '
        'created this way: the user sees the writing skill, the model and '
        'the sources on a card, can change them, and starts the writing '
        'themselves; nothing is written or charged until then. Never write '
        'a new document yourself. When the user asks for several documents, '
        'call this once for each, each with its own title.',
    parameters: {
      'type': 'object',
      'properties': {
        'skillId': {
          'type': 'string',
          'description':
              'The writing skill that fits the request best, exactly as the '
              'Documents section lists it — the general writing skill for a '
              'document no other skill fits. Leave it out only when you '
              'cannot tell; the user then chooses.',
        },
        'newTitle': {
          'type': 'string',
          'description': 'The title of the new document, in the task language.',
        },
        'request': {
          'type': 'string',
          'description':
              'What the user asked the document to cover, in their words '
              'where you can: its purpose, audience and anything they said '
              'it must include.',
        },
        'openQuestions': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Each point that neither the request nor the notes settle and '
              'that would make this a clearly different document, as a short '
              'question, the most important first. The user can talk them '
              'through before it is written. Empty, or left out, when nothing '
              'decisive is open.',
        },
      },
      'required': ['newTitle', 'request'],
      'additionalProperties': false,
    },
  ),
];

/// The questions a proposed document's [args] leave open, cleaned up; null
/// when there are none.
List<String>? proposedOpenQuestions(Map<String, dynamic> args) {
  final questions = [
    if (args['openQuestions'] case final List<dynamic> asked)
      for (final question in asked.whereType<String>())
        if (question.trim().isNotEmpty) question.trim(),
  ];
  return questions.isEmpty ? null : questions;
}
