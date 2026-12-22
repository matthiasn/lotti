import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';

void main() {
  group('eventAgentTools', () {
    test('exposes exactly narrate + observe + the two people reads + the '
        'language + the four proposals, and the deferred set is exactly '
        'the proposals', () {
      final names = eventAgentTools.map((t) => t.name).toSet();
      expect(names, {
        EventAgentToolNames.updateReport,
        EventAgentToolNames.recordObservations,
        EventAgentToolNames.listPeople,
        EventAgentToolNames.listEventPeople,
        EventAgentToolNames.setEventLanguage,
        EventAgentToolNames.suggestPerson,
        EventAgentToolNames.suggestFollowUpTask,
        EventAgentToolNames.suggestNote,
        EventAgentToolNames.suggestEventDuration,
      });
      // The people lists are reads and the language fills an empty field,
      // both run at once; suggesting someone or a note is the user's to
      // confirm, as a follow-up is.
      expect(eventDeferredTools, {
        EventAgentToolNames.suggestFollowUpTask,
        EventAgentToolNames.suggestPerson,
        EventAgentToolNames.suggestNote,
        EventAgentToolNames.suggestEventDuration,
      });
    });

    for (final (name, argument) in [
      (
        EventAgentToolNames.setEventLanguage,
        EventAgentLanguageToolArgs.languageCode,
      ),
      (EventAgentToolNames.suggestNote, EventAgentNoteToolArgs.text),
    ]) {
      test('$name takes exactly its one required argument', () {
        final tool = eventAgentTools.firstWhere((t) => t.name == name);
        final properties =
            tool.parameters['properties'] as Map<String, Object?>;

        expect(properties.keys, [argument]);
        expect(tool.parameters['required'], [argument]);
        expect(tool.parameters['additionalProperties'], isFalse);
      });
    }

    test('suggest_event_duration needs the days, the words that name them '
        'and why, and leaves the quotes of a photo-based end out', () {
      final tool = eventAgentTools.firstWhere(
        (t) => t.name == EventAgentToolNames.suggestEventDuration,
      );
      final properties = tool.parameters['properties'] as Map<String, Object?>;

      expect(
        properties.keys.toSet().difference(
          (tool.parameters['required']! as List<String>).toSet(),
        ),
        {
          EventAgentDurationToolArgs.startQuote,
          EventAgentDurationToolArgs.endQuote,
        },
      );
      // Added when it is queued, never the model's to send.
      expect(
        properties,
        isNot(contains(EventAgentDurationToolArgs.statedAt)),
      );
    });

    test('list_event_people takes no arguments', () {
      final tool = eventAgentTools.firstWhere(
        (t) => t.name == EventAgentToolNames.listEventPeople,
      );

      expect(tool.parameters['properties'], isEmpty);
      expect(tool.parameters['required'], isNull);
      expect(tool.parameters['additionalProperties'], isFalse);
    });

    test('suggest_person takes a person id from list_people, and an '
        'optional mention', () {
      final tool = eventAgentTools.firstWhere(
        (t) => t.name == EventAgentToolNames.suggestPerson,
      );
      final properties = tool.parameters['properties'] as Map<String, Object?>;

      expect(properties.keys, {
        EventAgentPersonToolArgs.personId,
        EventAgentPersonToolArgs.mention,
      });
      expect(tool.parameters['required'], [EventAgentPersonToolArgs.personId]);
      // The name the row shows is the strategy's to add, never the model's.
      expect(properties, isNot(contains(EventAgentPersonToolArgs.personName)));
    });

    // The strongest layer of the human-only invariant: there is no tool whose
    // name implies it could set the event's rating or cover. (Descriptions may
    // mention them — the update_report directive forbids touching them.) If a
    // future change adds such a tool, this fails CI rather than silently
    // breaking the invariant.
    test('no event tool name implies a rating/cover mutation', () {
      for (final tool in eventAgentTools) {
        expect(
          tool.name.toLowerCase(),
          isNot(anyOf(contains('rating'), contains('cover'), contains('star'))),
          reason: 'no event tool may set rating/cover: ${tool.name}',
        );
      }
    });

    // The event agent records observations through the shared contract,
    // whose priority/category enums are taken from the model enums.
    test('record_observations uses the shared observations schema', () {
      final tool = eventAgentTools.firstWhere(
        (t) => t.name == EventAgentToolNames.recordObservations,
      );

      expect(
        tool.parameters,
        recordObservationsParameters(textDescription: 'Observation content.'),
      );
    });
  });
}
