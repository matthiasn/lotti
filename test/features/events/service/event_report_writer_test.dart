import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/ai_config_factories.dart';

/// Lets something happen once, just before the row of a report is stored.
class _SlowDocuments extends TaskDocumentRepository {
  new(RealJournalPersistence harness, this._meanwhile)
    : super(
        journalDb: harness.journalDb,
        persistenceLogic: harness.persistenceLogic,
        journalRepository: harness.journalRepository(),
      );

  Future<void> Function()? _meanwhile;

  @override
  Future<TaskDocumentEntry?> createReport({
    required String eventId,
    required String title,
  }) async {
    await _meanwhile?.call();
    _meanwhile = null;
    return super.createReport(eventId: eventId, title: title);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final harness = RealJournalPersistence();
  late JournalRepository journal;
  late TaskDocumentRepository documents;
  late MockSkillInferenceRunner runner;
  late EventReportWriter writer;
  ResolvedProfile? profile;

  final day = DateTime(2024, 7, 6);
  final event = testRehearsalEvent.copyWith(
    meta: testRehearsalEvent.meta.copyWith(
      dateFrom: day.add(const Duration(hours: 14)),
      dateTo: day.add(const Duration(hours: 18)),
    ),
    data: testRehearsalEvent.data.copyWith(languageCode: 'de'),
  );
  final eventId = event.meta.id;

  const firstDraft =
      '{"paragraphs": [[{"text": "We rowed out at two.", "sources": [1, 2]}, '
      '{"text": "It rained.", "sources": []}]]}';

  Future<void> store(JournalEntity entry, {String? on}) =>
      harness.persistenceLogic.createDbEntity(
        entry,
        linkedId: on ?? eventId,
        shouldAddGeolocation: false,
      );

  /// Someone who was at the event.
  Future<void> storePerson() async {
    await harness.persistenceLogic.createDbEntity(
      testRelationship.copyWith(
        data: testRelationship.data.copyWith(nickname: 'Skipper'),
      ),
    );
    await harness.journalDb.upsertEntryLink(
      EntryLinkType.relationship.buildLink(
        id: 'with',
        fromId: testRelationship.meta.id,
        toId: eventId,
        createdAt: day,
        updatedAt: day,
        vectorClock: null,
      ),
    );
  }

  JournalAudio memo(String id, int hour, {String? text, bool? private}) =>
      testAudioEntryWithTranscripts.copyWith(
        meta: testAudioEntryWithTranscripts.meta.copyWith(
          id: id,
          private: private,
        ),
        data: testAudioEntryWithTranscripts.data.copyWith(
          dateFrom: day.add(Duration(hours: hour)),
        ),
        entryText: text == null ? null : EntryText(plainText: text),
      );

  void answer(String text) => when(
    () => runner.writeEventReport(
      profile: any(named: 'profile'),
      event: any(named: 'event'),
      sources: any(named: 'sources'),
      output: any(named: 'output'),
    ),
  ).thenAnswer((_) async => text);

  EventReportWriter newWriter() => EventReportWriter(
    runner: runner,
    documents: documents,
    journal: journal,
    resolveProfile: (_) async => profile,
    logger: MockDomainLogger(),
  );

  /// Answers with [text] once [change] happened, as if it did while the model
  /// was writing.
  void answerAfter(Future<void> Function() change, String text) =>
      when(
        () => runner.writeEventReport(
          profile: any(named: 'profile'),
          event: any(named: 'event'),
          sources: any(named: 'sources'),
          output: any(named: 'output'),
        ),
      ).thenAnswer((_) async {
        await change();
        return text;
      });

  /// What the model was sent last, and the version it was attributed to.
  (String, AiArtifactReference) sent() {
    final captured = verify(
      () => runner.writeEventReport(
        profile: profile!,
        event: any(named: 'event'),
        sources: captureAny(named: 'sources'),
        output: captureAny(named: 'output'),
      ),
    ).captured;
    return (
      captured[captured.length - 2] as String,
      captured.last as AiArtifactReference,
    );
  }

  void verifyNothingSent() => verifyNever(
    () => runner.writeEventReport(
      profile: any(named: 'profile'),
      event: any(named: 'event'),
      sources: any(named: 'sources'),
      output: any(named: 'output'),
    ),
  );

  setUp(() async {
    await harness.setUp();
    journal = harness.journalRepository();
    documents = TaskDocumentRepository(
      journalDb: harness.journalDb,
      persistenceLogic: harness.persistenceLogic,
      journalRepository: journal,
    );
    runner = MockSkillInferenceRunner();
    profile = ResolvedProfile(
      thinkingModelId: 'models/thinking',
      thinkingProvider: testInferenceProvider(),
    );
    writer = newWriter();
    answer(firstDraft);
    await harness.persistenceLogic.createDbEntity(event);
  });

  tearDown(harness.tearDown);

  Future<(TaskDocumentEntry, TaskDocumentVersionEntry)> drafted() async {
    await store(memo('memo', 20, text: 'So we rowed out at two.'));
    final result = await writer.write(eventId);
    final document = (await documents.document(result.documentId!))!;
    return (document, (await documents.currentVersion(document))!);
  }

  Future<void> setPrivate(bool private) async {
    final stored = (await harness.journalDb.journalEntityById(eventId))!;
    await harness.persistenceLogic.updateJournalEntity(
      stored,
      stored.meta.copyWith(private: private),
    );
  }

  group('a new report', () {
    test('is written from the memos, notes and photos in the order they '
        'happened, after the facts of the event', () async {
      final photo = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(id: 'photo'),
        data: testImageEntry.data.copyWith(
          capturedAt: day.add(const Duration(hours: 15)),
        ),
        entryText: const EntryText(plainText: 'The jetty'),
      );
      await store(photo);
      await store(
        AiResponseEntry(
          meta: testTextEntry.meta.copyWith(id: 'analysis'),
          data: const AiResponseData(
            model: 'm',
            systemMessage: '',
            prompt: '',
            thoughts: '',
            response: 'A long description.',
            tldr: 'A boat at a jetty.',
            type: AiResponseType.imageAnalysis,
          ),
        ),
        on: 'photo',
      );
      // Only a transcript, no text of its own yet.
      await store(memo('late', 21));
      await store(memo('memo', 20, text: 'So we rowed out at two.'));
      // Nothing to read in it.
      final silent = memo('silent', 22, text: '  ');
      await store(
        silent.copyWith(data: silent.data.copyWith(transcripts: const [])),
      );
      await store(testTask);
      await store(
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            id: 'note',
            dateFrom: day.add(const Duration(hours: 22)),
          ),
          entryText: const EntryText(plainText: 'Sore arms.'),
        ),
      );
      await storePerson();

      final result = await writer.write(eventId);

      final (message, output) = sent();
      expect(message, startsWith('Language: German'));
      final parts = [
        '''
<source number="1">
The event itself: ${event.data.title}
From Saturday 2024-07-06 14:00 to Saturday 2024-07-06 18:00
With: ${testRelationship.data.title} (Skipper)''',
        '''
<source number="2">
Photo, Saturday 2024-07-06 15:00:
Caption: The jetty
It shows: A boat at a jetty.
</source>''',
        '''
<source number="3">
Voice memo, Saturday 2024-07-06 20:00:
So we rowed out at two.
</source>''',
        '''
<source number="4">
Voice memo, Saturday 2024-07-06 21:00:
transcript
</source>''',
        '''
<source number="5">
Note, Saturday 2024-07-06 22:00:
Sore arms.
</source>''',
      ];
      final order = parts.map(message.indexOf).toList();
      expect(order, everyElement(isNonNegative));
      expect(order, [...order]..sort());
      expect(message, isNot(contains('number="6"')));

      final document = (await documents.document(result.documentId!))!;
      final version = (await documents.currentVersion(document))!;
      expect(document.data.title, event.data.title);
      expect(output.id, version.id);
      expect(version.data.author, TaskDocumentAuthor.agent);
      expect(version.data.markdown, 'We rowed out at two. It rained.');
      expect(version.data.sourceIds, ['photo', 'memo', 'late', 'note']);
      expect(version.data.passages, [
        DocumentPassage(
          text: 'We rowed out at two.',
          sourceIds: [eventId, 'photo'],
        ),
        const DocumentPassage(text: 'It rained.'),
      ]);
      expect(await documents.forTask(eventId), hasLength(1));
    });

    test('leaves what is private out of an event that is not', () async {
      await store(memo('memo', 20, text: 'So we rowed out at two.'));
      await store(memo('secret', 21, text: 'My secret.', private: true));

      final material = await writer.materialOf(event);
      expect(material.entries.map((it) => it.id), ['memo']);
      expect(material.withheld, 1);
      expect(material.hasReport, isFalse);
      final hidden = await writer.materialOf(
        event.copyWith(meta: event.meta.copyWith(private: true)),
      );
      expect(hidden.entries.map((it) => it.id), ['memo', 'secret']);
      expect(hidden.withheld, 0);

      await writer.write(eventId);
      expect(sent().$1, isNot(contains('My secret.')));
    });

    test(
      'is one for each event: a second one is not written over it',
      () async {
        final (document, version) = await drafted();
        sent();

        expect(
          (await writer.write(eventId)).problem,
          EventReportWriteProblem.changed,
        );
        verifyNothingSent();
        final held = await documents.forTask(eventId);
        expect(held.map((it) => it.id), [document.id]);
        expect(held.single.data.current?.id, version.id);
      },
    );

    for (final (name, change) in <(String, Future<void> Function())>[
      ('an event opened to others', () => setPrivate(false)),
      (
        'a deleted recording',
        () async => journal.deleteJournalEntity('secret'),
      ),
    ]) {
      test('is dropped when what it was written from may not be shown any '
          'more: $name', () async {
        await setPrivate(true);
        await store(memo('secret', 21, text: 'My secret.', private: true));
        answerAfter(change, firstDraft);

        expect(
          (await writer.write(eventId)).problem,
          EventReportWriteProblem.changed,
        );
        expect(await documents.forTask(eventId), isEmpty);
      });
    }

    test('is dropped when someone it may name was made private while the model '
        'wrote, and then names them no more', () async {
      await store(memo('memo', 20, text: 'So we rowed out at two.'));
      await storePerson();
      answerAfter(() async {
        final person = (await harness.journalDb.journalEntityById(
          testRelationship.meta.id,
        ))!;
        await harness.persistenceLogic.updateJournalEntity(
          person,
          person.meta.copyWith(private: true),
        );
      }, firstDraft);

      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.changed,
      );
      expect(await documents.forTask(eventId), isEmpty);
      expect(sent().$1, contains('Skipper'));

      expect((await writer.write(eventId)).problem, isNull);
      expect(sent().$1, isNot(contains('Skipper')));
    });

    test('is dropped when the event is opened to others just before it is '
        'stored, and then rests only on what all may read', () async {
      await store(memo('memo', 20, text: 'So we rowed out at two.'));
      await setPrivate(true);
      await store(memo('secret', 21, text: 'My secret.', private: true));
      documents = _SlowDocuments(harness, () => setPrivate(false));
      writer = newWriter();

      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.changed,
      );
      final report = (await documents.reportOf(eventId))!;
      expect(report.data.current, isNull);

      // That one stays as open as it was made.
      await setPrivate(true);
      expect((await writer.write(eventId)).problem, isNull);
      expect(sent().$1, isNot(contains('My secret.')));
      final version = (await documents.currentVersion(
        (await documents.document(report.id))!,
      ))!;
      expect(version.data.sourceIds, ['memo']);
    });

    test('is not written over one that is hidden as private', () async {
      await setPrivate(true);
      final (document, version) = await drafted();
      sent();
      await setPrivate(false);
      final flag = (await harness.journalDb.getConfigFlagByName('private'))!;
      await harness.journalDb.upsertConfigFlag(flag.copyWith(status: false));
      expect(await documents.forTask(eventId), isEmpty);

      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.changed,
      );
      verifyNothingSent();
      expect(
        (await documents.document(document.id))!.data.current?.id,
        version.id,
      );
    });

    test('is not written without a model, without anything recorded or for an '
        'event that is gone, and then nothing is sent', () async {
      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.nothingNew,
      );
      expect(
        (await writer.write('gone')).problem,
        EventReportWriteProblem.failed,
      );
      profile = null;
      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.noModel,
      );
      verifyNothingSent();
    });

    test('leaves no document behind when the call fails or its answer holds no '
        "sentence, and passes on the provider's words", () async {
      await store(memo('memo', 20, text: 'So we rowed out at two.'));
      answer('Sorry.');
      expect(
        (await writer.write(eventId)).problem,
        EventReportWriteProblem.failed,
      );
      when(
        () => runner.writeEventReport(
          profile: any(named: 'profile'),
          event: any(named: 'event'),
          sources: any(named: 'sources'),
          output: any(named: 'output'),
        ),
      ).thenThrow(
        const InferenceHttpException(
          'Insufficient credits.',
          provider: 'Penguin AI',
          statusCode: 402,
        ),
      );
      final failed = await writer.write(eventId);
      expect(failed.problem, EventReportWriteProblem.failed);
      expect(failed.detail, contains('Insufficient credits.'));
      expect(await documents.forTask(eventId), isEmpty);
    });
  });

  group('what was recorded since', () {
    const addition =
        '{"changes": [{"after": 1, "sentences": [{"text": "Skipper lost an '
        'oar.", "sources": [2]}]}]}';

    test(
      'goes into the open report, over the version it was read from',
      () async {
        final (document, first) = await drafted();
        expect(
          (await writer.addTo(eventId, document.id)).problem,
          EventReportWriteProblem.nothingNew,
        );
        await store(memo('later', 23, text: 'Skipper lost an oar!'));
        answer(addition);

        final result = await writer.addTo(eventId, document.id);

        expect(result.problem, isNull);
        final (message, _) = sent();
        expect(message, contains('1. We rowed out at two.\n2. It rained.'));
        expect(message, isNot(contains('So we rowed out at two.')));
        final version = (await documents.currentVersion(
          (await documents.document(document.id))!,
        ))!;
        expect(
          version.data.markdown,
          'We rowed out at two. Skipper lost an oar. It rained.',
        );
        expect(version.data.baseVersionId, first.id);
        expect(version.data.sourceIds, ['memo', 'later']);
        expect(
          version.data.passages?.map((it) => it.sourceIds),
          [
            [eventId, 'memo'],
            ['later'],
            isEmpty,
          ],
        );
      },
    );

    test('keeps what is private out of a report from before the event was '
        'private', () async {
      final (document, _) = await drafted();
      await setPrivate(true);
      await store(memo('secret', 23, text: 'My secret.', private: true));

      // Nor is it said to be missing: it is one that stays out.
      final material = await writer.materialOf(
        (await journal.getJournalEntityById(eventId))! as JournalEvent,
      );
      expect(material.entries.map((it) => it.id), ['memo']);
      expect(material.withheld, 1);
      expect(
        (await writer.addTo(eventId, document.id)).problem,
        EventReportWriteProblem.nothingNew,
      );
    });

    test(
      'goes into a closed one when the user asks for it, which is then theirs '
      'to confirm again',
      () async {
        final (document, first) = await drafted();
        await documents.close(documentId: document.id, versionId: first.id);
        await store(memo('later', 23, text: 'Skipper lost an oar!'));
        answer(addition);

        expect((await writer.addTo(eventId, document.id)).problem, isNull);

        final stored = (await documents.document(document.id))!;
        expect(stored.data.closing?.versionId, first.id);
        expect(stored.data.isClosed, isFalse);
        expect(
          (await documents.currentVersion(stored))!.data.sourceIds,
          contains('later'),
        );
      },
    );

    test('that adds nothing leaves a closed one closed', () async {
      final (document, first) = await drafted();
      await documents.close(documentId: document.id, versionId: first.id);
      await store(memo('later', 23, text: 'As I said, we rowed.'));
      answer('{"changes": []}');

      expect(
        (await writer.addTo(eventId, document.id)).problem,
        EventReportWriteProblem.nothingNew,
      );
      expect((await documents.document(document.id))!.data.isClosed, isTrue);
    });

    test('is dropped when it is made private while the model writes', () async {
      final (document, first) = await drafted();
      await store(memo('later', 23, text: 'Skipper lost an oar!'));
      answerAfter(() async {
        final later = (await harness.journalDb.journalEntityById('later'))!;
        await harness.persistenceLogic.updateJournalEntity(
          later,
          later.meta.copyWith(private: true),
        );
      }, addition);

      expect(
        (await writer.addTo(eventId, document.id)).problem,
        EventReportWriteProblem.changed,
      );
      expect(
        (await documents.document(document.id))!.data.current?.id,
        first.id,
      );
    });

    test('goes in alone when only it was asked for', () async {
      final (document, _) = await drafted();
      await store(memo('waiting', 22, text: 'Not asked for.'));
      await store(memo('later', 23, text: 'Skipper lost an oar!'));
      answer(addition);

      await writer.addTo(eventId, document.id, only: {'later'});

      expect(sent().$1, isNot(contains('Not asked for.')));
      final version = (await documents.currentVersion(
        (await documents.document(document.id))!,
      ))!;
      expect(version.data.sourceIds, ['memo', 'later']);
    });

    test('is not sent for a report that is gone', () async {
      await store(memo('later', 23, text: 'Skipper lost an oar!'));
      expect(
        (await writer.addTo(eventId, 'gone')).problem,
        EventReportWriteProblem.changed,
      );
      verifyNothingSent();
    });

    test('stays unread when none of its changes can be made', () async {
      final (document, first) = await drafted();
      await store(memo('later', 23, text: 'Skipper lost an oar!'));
      answer('{"changes": [{"sentences": [{"text": "Lost."}]}]}');

      expect(
        (await writer.addTo(eventId, document.id)).problem,
        EventReportWriteProblem.failed,
      );
      final stored = (await documents.document(document.id))!;
      expect(stored.data.current?.id, first.id);
    });

    test(
      'does not go into one the user closed while the model writes',
      () async {
        final (document, first) = await drafted();
        await store(memo('later', 23, text: 'Skipper lost an oar!'));
        answerAfter(
          () => documents.close(documentId: document.id, versionId: first.id),
          addition,
        );

        expect(
          (await writer.addTo(eventId, document.id)).problem,
          EventReportWriteProblem.changed,
        );
        expect(await documents.versions(document.id), hasLength(1));
      },
    );

    test('changes nothing when the answer cannot be read', () async {
      final (document, first) = await drafted();
      await store(memo('later', 23, text: 'Skipper lost an oar!'));
      answer('No.');

      expect(
        (await writer.addTo(eventId, document.id)).problem,
        EventReportWriteProblem.failed,
      );
      expect(
        (await documents.document(document.id))!.data.current?.id,
        first.id,
      );
    });
  });
}
