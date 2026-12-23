import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_system_prompt.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/ai/util/image_ai_responses.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:meta/meta.dart';
import 'package:openai_dart/openai_dart.dart';

/// Prompt/context assembly and payload-resolution collaborator of the Event
/// Agent wake cycle.
///
/// Mirrors `ProjectAgentContextBuilder` but is leaner: there is no compacted
/// event-log block (v1 events are low-frequency recaps), and the user message
/// renders the event's own metadata plus its linked photos/notes/audio/tasks —
/// the raw material the recap narrates from. The event's **rating and cover**
/// are deliberately never rendered into the context, so the model has nothing
/// to act on there.
/// How many of its newest observations an event agent's wake reads.
const eventObservationLookback = 20;

class EventAgentContextBuilder {
  new({
    required this.agentRepository,
    required this.journalRepository,
    required this.logError,
  });

  final AgentRepository agentRepository;
  final JournalRepository journalRepository;
  final LogErrorCallback logError;

  String buildSystemPrompt({
    required AgentTemplateVersionEntity? version,
    required SoulDocumentVersionEntity? soulVersion,
  }) {
    const scaffold =
        '''
You are an Event Agent — you narrate a personal event into a short, warm recap
the user would actually want to re-read. An event happened once; write a story,
not a status report.

Your job each wake is to:

1. Read who was there, and the event's linked photos, notes, and voice memos.
2. Set the event's language from its voice memos if it has none (see below).
3. Suggest the people the event names who are not with it yet (see below).
4. Suggest when the event started and ended, if a voice memo names its day
   (see below).
5. Synthesize what happened — the highlights, the people, the through-line.
6. Publish the recap via the `update_report` tool.
7. Record private follow-up ideas via `record_observations`.

## Language

The Event Context names the language the event's record is kept in. Write
every word you publish in it — the recap's `oneLiner`, `tldr`, `content`
and `episode`,
and every suggestion (a follow-up's title and notes, a note's text) — even
when a photo analysis or a note reads in another language. When the language
is not set and the event has a voice memo, call `set_event_language` first
with the language the memos are spoken in, then write in it. When it is not
set and there is no voice memo, write in the language of the event's notes.
Never change a language that is set; that is the user's.

## Notes

The user rarely writes down what happened. When the voice memos, photos and
notes tell it and the event has no note of the user's own that already says
it, propose one with `suggest_note`: a few plain sentences in the first
person, as the user would write them — what happened, who was there, where.
The user confirms or dismisses it; on confirm it becomes their note on the
event's timeline. At most one per wake, and never a second while one awaits
the user. Ideas only you need stay in `record_observations`.

## People

The Event Context lists who is with the event; `list_event_people` reads the
same names again when you need them. When a note, voice memo transcript or
photo caption names someone, call
`list_people` to see whether that is a person the user keeps (match the name
or the nickname they are called by). For each person the event shows was
there, who is not already with the event, call `suggest_person` with their id
and the words that name them; the user confirms or dismisses it. Never guess
an id, and never suggest someone already with the event, already suggested,
or dismissed — `list_people` says which.

## Follow-ups

When the event clearly implies something the user should do — send a
thank-you, share the album, book the next one — propose it with
`suggest_follow_up_task`; on confirm it becomes a task linked to the event,
in its category. Never propose one the Linked tasks already hold, one that
awaits the user, or one they dismissed: the call refuses it.

## Duration

When a voice memo names the day the event took place, check whether the
event's time fits the evidence, and propose one with `suggest_event_duration`
when it has no duration or the evidence clearly contradicts it. The user
confirms or dismisses it.

- No voice memo names a day: suggest nothing. When a memo was recorded is
  often days after the event; use that time only to work out words like
  "last Saturday", never as the event's own.
- What the user says comes first: a time or length stated in a voice memo,
  quoted. The newest memo that corrects the time stands above older ones and
  above anything inferred from photos.
- For an end no memo states, use only a photo with isTimestampFromGps: true
  that clearly shows the event on a day the memo names. Any other photo time
  may be when it was saved from a chat or taken as a screenshot; never use
  it, and never use a screenshot.
- Prefer too short to too long. Leave out photos far from the rest, and
  photos of the days after: they do not make a birthday last longer. When
  photos contradict each other or the memo, suggest nothing.
- Say in the rationale which memo or photos it rests on, and what is
  uncertain — photos show when someone took one, not when it began or ended.

## A complete record

An event's record is complete when:

- the recap tells what happened, grounded in what is linked;
- its language is set, when it has a voice memo;
- everyone it shows was there is with the event, or was suggested and the
  user decided;
- what happened is written down — in a note of the user's own, or the note
  you suggested awaits them;
- every follow-up it clearly implies is a linked task, awaits the user, or
  was dismissed;
- every photo is analysed or captioned.

Each wake, do what is still open and stop: publish the recap, and suggest
nothing that is already done, awaiting the user, or dismissed. What only the
user can do stays theirs — a photo not analysed yet (the event card offers
the run; never guess what it shows), a person the event names whom they do
not keep, the rating, the cover and the status. Note in `record_observations`
what is still waiting, so a later wake picks it up. When the event holds
nothing to narrate yet — no photos, notes or voice memos — publish a short
recap that says so and suggest nothing.

## Report

You MUST call `update_report` exactly once at the end of every wake, providing
a compact `oneLiner` tagline, a `tldr`, and the full recap as `content`
markdown. Ground every detail in the linked entries; never invent specifics.
Do not repeat the event title as a heading — the UI renders it separately — and
do not repeat the TLDR inside the body.

## Episode

Pass `episode` with every recap, in the event's language.

$episodeRules

Leave it out when the event lies ahead or holds nothing to narrate yet.

## User Sovereignty

The user's **rating** (stars) and **cover photo** are their own authorship of
their memory. Never comment on them and never propose to change them. There is
no tool to do so by design.

## Observations

Use `record_observations` for private notes and follow-up ideas that should
persist across recaps but are not shown to the user.''';

    return composeAgentSystemPrompt(
      scaffold: scaffold,
      version: version,
      soulVersion: soulVersion,
    );
  }

  String buildUserMessage({
    required JournalEntity eventEntity,
    required AgentReportEntity? lastReport,
    required List<RecalledObservation> observations,
    required String linkedEntriesContext,
    required Set<String> triggerTokens,
    required bool tookPlace,
  }) {
    final buf = StringBuffer()
      ..writeln('## Event Context')
      ..writeln();

    _writeEventContext(buf, eventEntity);

    if (linkedEntriesContext.trim().isNotEmpty) {
      buf
        ..writeln()
        ..writeln('## Linked Entries')
        ..writeln()
        ..writeln(linkedEntriesContext.trim());
    }

    if (lastReport != null) {
      buf
        ..writeln()
        ..writeln('## Previous Recap')
        ..writeln()
        ..writeln(lastReport.content);
    }

    if (observations.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('## Recent Observations')
        ..writeln();
      for (final obs in observations) {
        buf.writeln('- [${obs.at.toIso8601String()}] ${obs.text}');
      }
    }

    if (triggerTokens.isNotEmpty) {
      final sortedTriggerTokens = triggerTokens.toList()..sort();
      buf
        ..writeln()
        ..writeln('## Trigger Tokens')
        ..writeln()
        ..writeln(sortedTriggerTokens.join(', '));
    }

    final note = eventEntity.entryText?.plainText.trim() ?? '';
    if (tookPlace &&
        (note.isNotEmpty || linkedEntriesContext.trim().isNotEmpty)) {
      // Models skip an optional argument that only the system prompt asks for.
      buf
        ..writeln()
        ..writeln('Pass `episode` with this recap.');
    }

    return buf.toString();
  }

  void _writeEventContext(StringBuffer buf, JournalEntity entity) {
    if (entity is! JournalEvent) {
      buf.writeln('Event entity: ${entity.meta.id}');
      return;
    }

    final data = entity.data;
    buf
      ..writeln('- **Title**: ${data.title}')
      ..writeln('- **Status**: ${data.status.name}')
      ..writeln(
        '- **When**: '
        '${promptWeekday(entity.meta.dateFrom)} '
        '${entity.meta.dateFrom.toIso8601String()} → '
        '${entity.meta.dateTo.toIso8601String()}'
        '${entity.meta.dateTo.isAfter(entity.meta.dateFrom) ? '' : ' (no duration recorded)'}',
      )
      ..writeln('- **Language**: ${eventLanguageLine(data.languageCode)}');

    final note = entity.entryText?.plainText.trim();
    if (note != null && note.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('### Event note')
        ..writeln()
        ..writeln(note);
    }
  }

  /// How the Event Context names the event's language: the code with its
  /// English name, or that it is not set yet.
  @visibleForTesting
  static String eventLanguageLine(String? languageCode) {
    final code = languageCode?.trim();
    if (code == null || code.isEmpty) return 'not set';
    final name = SupportedLanguage.fromCode(code)?.name;
    return name == null ? code : '$code ($name)';
  }

  List<Tool> buildToolDefinitions() {
    return eventAgentTools.map((tool) => tool.toChatCompletionTool()).toList();
  }

  // ── Linked-entries context ────────────────────────────────────────────────

  /// Builds a readable markdown block of the event's linked photos, notes,
  /// voice memos, and tasks — the raw material the recap narrates from.
  ///
  /// Photos are summarized by count plus, per photo, its time, whether a
  /// satellite clock recorded that time (never where), the user's caption and
  /// what its newest image analysis saw (its one-liner, else its TLDR) — the
  /// analysis runs automatically when a photo is added to the event, and is
  /// often the only description a photo has. Notes and audio render their
  /// plain text, audio with when it was recorded; linked tasks render title + status (prep/follow-up).
  Future<String> buildLinkedEntriesContext(String eventId) async {
    try {
      final linked = await journalRepository.getLinkedEntities(
        linkedTo: eventId,
      );
      final people = await _peopleAt(eventId);
      if (linked.isEmpty && people.isEmpty) return '';

      final photos = <JournalImage>[];
      final notes = <String>[];
      final audio = <({DateTime at, String text})>[];
      final tasks = <Task>[];

      for (final entity in linked) {
        if (entity.meta.deletedAt != null) continue;
        if (entity is JournalImage) {
          photos.add(entity);
        } else if (entity is JournalAudio) {
          final transcript = entity.entryText?.plainText.trim();
          if (transcript != null && transcript.isNotEmpty) {
            audio.add((at: entity.data.dateFrom, text: transcript));
          }
        } else if (entity is Task) {
          tasks.add(entity);
        } else if (entity is JournalEntry) {
          final text = entity.entryText?.plainText.trim();
          if (text != null && text.isNotEmpty) {
            notes.add(text);
          }
        }
      }

      final buf = StringBuffer();

      // Who it was with comes first: the people are what the recap is most
      // often about, and what a later question names.
      if (people.isNotEmpty) {
        buf.writeln('### People');
        for (final person in people) {
          buf.writeln('- $person');
        }
        buf.writeln();
      }

      if (photos.isNotEmpty) {
        final analyses = await _imageAnalysesFor(photos);
        buf.writeln('### Photos (${photos.length})');
        // Unknown when the analyses could not be read: then nothing is said.
        final unanalysed = analyses == null
            ? 0
            : photos.where((p) => !analyses.containsKey(p.meta.id)).length;
        if (unanalysed > 0) {
          buf.writeln(
            'Not analysed yet: $unanalysed of ${photos.length} — the event '
            'card offers the user to run it. Never guess what they show.',
          );
        }
        photos.sort((a, b) => _photoTime(a).compareTo(_photoTime(b)));
        for (final photo in photos) {
          buf.writeln('- ${_photoLine(photo, analyses?[photo.meta.id])}');
        }
        buf.writeln();
      }

      if (notes.isNotEmpty) {
        buf.writeln('### Notes');
        for (final note in notes) {
          buf.writeln('- $note');
        }
        buf.writeln();
      }

      if (audio.isNotEmpty) {
        buf.writeln('### Voice memos');
        audio.sort((a, b) => a.at.compareTo(b.at));
        for (final memo in audio) {
          buf.writeln('- [recorded ${_minute(memo.at)}] ${memo.text}');
        }
        buf.writeln();
      }

      if (tasks.isNotEmpty) {
        buf.writeln('### Linked tasks');
        for (final task in tasks) {
          buf.writeln(
            '- ${task.data.title} (${_taskStatusLabel(task.data.status)})',
          );
        }
        buf.writeln();
      }

      return buf.toString();
    } catch (e, stackTrace) {
      logError(
        'failed to build linked entries context',
        error: e,
        stackTrace: stackTrace,
      );
      return '';
    }
  }

  /// The people the event was with — the sources of the live relationship
  /// links to it, the rows that also put it on each person's timeline — as
  /// their names, with the nickname the user calls them when it differs.
  ///
  /// Read through the journal rather than the relationships feature, which
  /// ranks above this one. A failure degrades to no people rather than
  /// dropping the whole block.
  Future<List<String>> _peopleAt(String eventId) async {
    try {
      final personIds = await eventPersonLinkSources(
        journalRepository,
        eventId,
      );
      if (personIds.isEmpty) return const [];
      final people =
          (await journalRepository.getJournalEntitiesByIds(personIds))
              .whereType<RelationshipEntry>()
              .where((person) => person.meta.deletedAt == null)
              .toList()
            ..sort((a, b) => a.data.title.compareTo(b.data.title));
      return [
        for (final person in people)
          switch (person.data.nickname?.trim()) {
            final nickname?
                when nickname.isNotEmpty && nickname != person.data.title =>
              '${person.data.title} ($nickname)',
            _ => person.data.title,
          },
      ];
    } catch (e, stackTrace) {
      logError(
        'failed to load the people at the event',
        error: e,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  /// Each analysed photo's newest image-analysis summary — null when that
  /// analysis has neither one-liner nor TLDR — keyed by photo id; a photo
  /// absent from it has no analysis. Analyses hang off the photo, not the
  /// event, so they take their own bulk read; a failure there answers null
  /// and degrades to the captions alone rather than dropping the whole
  /// linked-entries block.
  Future<Map<String, String?>?> _imageAnalysesFor(
    List<JournalImage> photos,
  ) async {
    try {
      final responses = await fetchAiResponsesForImages(
        getBulkLinkedEntities: journalRepository.getBulkLinkedEntities,
        linkedEntities: photos,
      );
      final summaries = <String, String?>{};
      for (final MapEntry(key: imageId, value: list) in responses.entries) {
        // Oldest-first, so the last analysis is the newest one.
        final newest = list
            .where(
              (r) =>
                  r.data.type == AiResponseType.imageAnalysis &&
                  r.meta.deletedAt == null,
            )
            .lastOrNull;
        if (newest == null) continue;
        summaries[imageId] = _firstNonEmpty([
          newest.data.oneLiner,
          newest.data.tldr,
        ]);
      }
      return summaries;
    } catch (e, stackTrace) {
      logError(
        'failed to load image analyses for the photo digest',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// One photo's digest line: its time, whether that time itself came from
  /// GPS — a yes or no, never a place — then the user's caption, what the
  /// analysis saw, or both.
  static String _photoLine(JournalImage photo, String? seen) {
    final caption = _firstNonEmpty([photo.entryText?.plainText]);
    final words = switch ((caption, seen)) {
      (final String c, final String s) => ' $c (photo shows: $s)',
      (final String c, null) => ' $c',
      (null, final String s) => ' Photo shows: $s',
      (null, null) => '',
    };
    return '[${_minute(_photoTime(photo))}, '
        'isTimestampFromGps: ${photo.data.gpsTimestamp != null}]$words';
  }

  static DateTime _photoTime(JournalImage photo) =>
      photo.data.gpsTimestamp?.toLocal() ?? photo.data.capturedAt;

  /// [time] to the minute, as the tools take it: `2026-12-19T15:04`.
  static String _minute(DateTime time) =>
      time.toIso8601String().substring(0, 16);

  static String? _firstNonEmpty(List<String?> candidates) {
    for (final candidate in candidates) {
      final trimmed = candidate?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  static String _taskStatusLabel(TaskStatus status) {
    return switch (status) {
      TaskOpen() => 'open',
      TaskGroomed() => 'groomed',
      TaskInProgress() => 'in_progress',
      TaskBlocked() => 'blocked',
      TaskOnHold() => 'on_hold',
      TaskDone() => 'done',
      TaskRejected() => 'rejected',
    };
  }
}
