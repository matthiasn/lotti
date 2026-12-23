import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  const agentId = 'planner-1';
  const dayId = 'dayplan-2026-12-18';
  final day = DateTime(2026, 12, 18);
  final startedAt = DateTime(2026, 12, 18, 21, 5);
  final bench = RealJournalPersistence();
  late Directory temp;
  late MockDomainLogger logger;
  late DayRecapKeeper keeper;

  setUp(() async {
    await bench.setUp();
    temp = Directory.systemTemp.createTempSync('recap');
    logger = MockDomainLogger();
    keeper = DayRecapKeeper(
      persistence: bench.persistenceLogic,
      logger: logger,
    );
  });
  tearDown(() async {
    temp.deleteSync(recursive: true);
    await bench.tearDown();
  });

  SpokenTake take(
    String words, {
    List<AudioTimedSegment>? segments,
    bool named = false,
  }) {
    final file = File('${temp.path}/${words.hashCode}.m4a')
      ..writeAsBytesSync([1, 2, 3, words.length]);
    return SpokenTake(
      filePath: file.path,
      transcript: words,
      startedAt: startedAt,
      duration: const Duration(seconds: 40),
      segments: segments,
      heardBy: named
          ? (
              provider: AiConfigInferenceProvider(
                id: 'provider-1',
                baseUrl: 'https://example.invalid',
                apiKey: 'key',
                name: 'Ice Speech',
                createdAt: startedAt,
                inferenceProviderType: InferenceProviderType.mistral,
              ),
              model: AiConfigModel(
                id: 'model-1',
                name: 'Listener',
                providerModelId: 'listener-1',
                inferenceProviderId: 'provider-1',
                createdAt: startedAt,
                inputModalities: const [Modality.audio],
                outputModalities: const [Modality.text],
                isReasoningModel: false,
              ),
            )
          : null,
    );
  }

  Future<List<JournalAudio>> kept() async =>
      (await bench.journalDb.getLinkedEntities(
        dayId,
      )).whereType<JournalAudio>().toList();

  test('a recap becomes a recording about its day, with its words, its times '
      'and its best moment, and the temporary file goes', () async {
    const words = 'The airlock held. We had soup for twelve.';
    final said = take(
      words,
      named: true,
      segments: const [
        AudioTimedSegment(
          text: 'The airlock held.',
          startMilliseconds: 0,
          endMilliseconds: 1500,
        ),
        AudioTimedSegment(
          text: 'We had soup for twelve.',
          startMilliseconds: 1500,
          endMilliseconds: 4000,
        ),
      ],
    );
    keeper.hold(agentId, [said]);

    await keeper.keep(
      agentId: agentId,
      dayId: dayId,
      day: day,
      isRecap: true,
      bestMoment: 'we had soup for twelve',
    );

    final recording = (await kept()).single;
    expect(recording.entryText?.plainText, words);
    expect(recording.meta.dateFrom, startedAt);
    expect(recording.data.duration, const Duration(seconds: 40));
    expect(recording.data.referencedDay, DateTime.utc(2026, 12, 18));
    // Not a capture for the old planner, which would transcribe it again.
    expect(recording.data.dayContext, isNull);
    final transcript = recording.data.transcripts!.single;
    expect(transcript.transcript, words);
    expect(transcript.library, 'Ice Speech');
    expect(transcript.model, 'listener-1');
    final highlight = recording.data.highlight!;
    expect(highlight.quote, 'We had soup for twelve.');
    expect(highlight.startMilliseconds, 1500);
    expect(highlight.endMilliseconds, 4000);
    final stored = File(await AudioUtils.getFullAudioPath(recording));
    expect(stored.readAsBytesSync(), [1, 2, 3, words.length]);
    expect(File(said.filePath).existsSync(), isFalse);
  });

  test('a take whose file is gone already is let go of all the same', () async {
    final gone = take('The airlock held.');
    File(gone.filePath).deleteSync();
    final other = take('Then soup.');
    await keeper.discard([gone, other]);
    expect(File(other.filePath).existsSync(), isFalse);
  });

  test('in the app it stores through the persistence layer', () async {
    final container = ProviderContainer(
      overrides: [
        persistenceLogicProvider.overrideWithValue(bench.persistenceLogic),
        domainLoggerProvider.overrideWithValue(logger),
      ],
    );
    addTearDown(container.dispose);
    keeper = container.read(dayRecapKeeperProvider)
      ..hold(agentId, [take('The airlock held.')]);
    await keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: true);
    expect(await kept(), hasLength(1));
  });

  test('two takes of one minute are two recordings', () async {
    keeper.hold(agentId, [take('The airlock held.'), take('Then soup.')]);

    await keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: true);

    final recordings = await kept();
    expect(
      {for (final it in recordings) it.entryText?.plainText},
      {
        'The airlock held.',
        'Then soup.',
      },
    );
    expect({for (final it in recordings) it.data.audioFile}, hasLength(2));
  });

  test('an instruction is not kept, and its audio goes once it is '
      'answered', () async {
    final said = take('Move the gym to five.');
    keeper.hold(agentId, [said]);

    // Yesterday's summary, written in the same turn from facts.
    await keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: false);
    expect(await kept(), isEmpty);
    expect(File(said.filePath).existsSync(), isTrue);

    await keeper.letGo(agentId);
    expect(File(said.filePath).existsSync(), isFalse);
    await keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: true);
    expect(await kept(), isEmpty);
  });

  test('a quote from the words says they were about the day; one from '
      'elsewhere does not', () async {
    keeper.hold(agentId, [take('The airlock held.')]);

    await keeper.keep(
      agentId: agentId,
      dayId: dayId,
      day: day,
      isRecap: false,
      bestMoment: 'The hatch held.',
    );
    expect(await kept(), isEmpty);

    await keeper.keep(
      agentId: agentId,
      dayId: dayId,
      day: day,
      isRecap: false,
      bestMoment: 'The airlock held.',
    );
    expect((await kept()).single.data.highlight?.quote, 'The airlock held.');
  });

  test("another day's planner does not get at the words", () async {
    keeper.hold(agentId, [take('The airlock held.')]);

    await keeper.keep(
      agentId: 'planner-2',
      dayId: dayId,
      day: day,
      isRecap: true,
    );
    expect(await kept(), isEmpty);
  });

  test('a take whose file is gone is reported, and the next one is '
      'kept', () async {
    final gone = take('The airlock held.');
    File(gone.filePath).deleteSync();
    keeper.hold(agentId, [gone, take('Then soup.')]);

    await keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: true);

    expect((await kept()).single.entryText?.plainText, 'Then soup.');
    verify(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'dayRecap.keep',
      ),
    ).called(1);
    // Nothing empty is left where the recording would have been.
    final folder = File(
      await AudioUtils.getFullAudioPath((await kept()).single),
    ).parent;
    expect(folder.listSync().whereType<File>(), hasLength(1));
  });

  group('a recap that could not be stored', () {
    late MockPersistenceLogic persistence;
    var stores = true;
    var links = true;

    setUpAll(() => registerFallbackValue(testTextEntry));
    setUp(() {
      stores = links = true;
      persistence = MockPersistenceLogic();
      final real = bench.persistenceLogic;
      when(
        () => persistence.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
        ),
      ).thenAnswer(
        (it) => real.createMetadata(
          dateFrom: it.namedArguments[#dateFrom] as DateTime?,
          dateTo: it.namedArguments[#dateTo] as DateTime?,
        ),
      );
      when(() => persistence.createDbEntity(any())).thenAnswer(
        (it) async =>
            stores &&
            await real.createDbEntity(
                  it.positionalArguments.single as JournalEntity,
                ) ==
                true,
      );
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((it) {
        if (!links) throw StateError('disk full');
        return real.createLink(
          fromId: it.namedArguments[#fromId] as String,
          toId: it.namedArguments[#toId] as String,
        );
      });
      keeper = DayRecapKeeper(persistence: persistence, logger: logger);
    });

    Future<void> keep() =>
        keeper.keep(agentId: agentId, dayId: dayId, day: day, isRecap: true);

    test('keeps its audio when the turn is over, and is stored with the '
        'next one', () async {
      stores = false;
      final said = take('The airlock held.');
      keeper.hold(agentId, [said]);
      await keep();
      await keeper.letGo(agentId);
      expect(await kept(), isEmpty);
      expect(File(said.filePath).existsSync(), isTrue);

      stores = true;
      await keeper.letGo(agentId);
      expect((await kept()).single.entryText?.plainText, 'The airlock held.');
      expect(File(said.filePath).existsSync(), isFalse);
      await keeper.letGo(agentId);
      expect(await kept(), hasLength(1));
    });

    test('but only missed its link to the day gets that, not a second '
        'recording', () async {
      links = false;
      keeper.hold(agentId, [take('The airlock held.')]);
      await keep();
      expect(await kept(), isEmpty);

      links = true;
      await keeper.letGo(agentId);
      expect(await kept(), hasLength(1));
      verify(() => persistence.createDbEntity(any())).called(1);
    });
  });
}
