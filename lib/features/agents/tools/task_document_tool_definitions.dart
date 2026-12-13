import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/tool_result_pager.dart';

/// Tools for the markdown documents a task holds (ADR 0167).
///
/// The wake lists the task's documents by id and title only. The agent reads
/// one in full on request, and writes a new version — or a first document —
/// only when the user asked for it. The version is the document's text at
/// once; every earlier version stays in its history, where the user goes back
/// to one.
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
        'Write the full text of a document of this task, as markdown: a '
        'new version of a listed document (documentId), or a first version '
        'of a new one (newTitle). Only when the user asked for a document or '
        'for changes to one, in a voice note, a note or a chat message — '
        'never because new material arrived. It becomes the document at '
        'once, with no confirmation; earlier versions stay in its history. '
        'Write the whole document, not a diff.',
    parameters: {
      'type': 'object',
      'properties': {
        'documentId': {
          'type': 'string',
          'description':
              'The document to revise, as listed in the Documents section. '
              'Omit it to create a document.',
        },
        'newTitle': {
          'type': 'string',
          'description':
              'The title of a new document, in the task language. Only '
              'without documentId.',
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
              'One sentence on what this version changes, or what the new '
              'document holds, for the user reading its history.',
        },
      },
      'required': ['markdown', 'changeSummary'],
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: TaskAgentToolNames.writeDocumentWithSkill,
    description:
        'Create a new document with one of the writing skills listed under '
        'Documents, when the user asked for a document that skill fits. Do '
        'not write the document yourself: a dedicated call writes it with '
        "the skill's instructions, from your request and the full task "
        'context, its log included, and it becomes a document at once. To '
        'change a document the task holds, read it and write a new version '
        'with ${TaskAgentToolNames.writeDocumentVersion} instead.',
    parameters: {
      'type': 'object',
      'properties': {
        'skillId': {
          'type': 'string',
          'description':
              'The id of the writing skill, exactly as the Documents section '
              'lists it.',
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
      },
      'required': ['skillId', 'newTitle', 'request'],
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: TaskAgentToolNames.proposeDocument,
    description:
        'Propose a new document for the user to review before it is written, '
        'when the user asked for a document a writing skill may fit but it '
        'is unclear which, or when ${TaskAgentToolNames.writeDocumentWithSkill} '
        'refused because no model is available for the skill. The user sees '
        'the skill, the model and the sources, can change them, and starts '
        'the writing themselves; nothing is written or charged until then. '
        'Do not write the document yourself.',
    parameters: {
      'type': 'object',
      'properties': {
        'skillId': {
          'type': 'string',
          'description':
              'Your best guess at the writing skill, exactly as the '
              'Documents section lists it. Leave it out when you cannot '
              'tell; the user then chooses.',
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
      },
      'required': ['newTitle', 'request'],
      'additionalProperties': false,
    },
  ),
];
