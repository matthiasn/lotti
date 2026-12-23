import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

final _now = DateTime(2026, 12, 23, 12);

JournalAudio _note(String id) {
  final at = DateTime(2026, 12, 20, 9);
  return JournalEntity.journalAudio(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: AudioData(
      dateFrom: at,
      dateTo: at,
      audioFile: '$id.m4a',
      audioDirectory: '/audio/',
      duration: const Duration(seconds: 30),
    ),
  ) as JournalAudio;
}

void main() {
  late MockJournalDb db;
  late MockSettingsDb settings;
  late MockUpdateNotifications updates;
  late MockDomainLogger logger;
  late StreamController<Set<String>> updateStream;
  late StreamController<bool> flag;
  late bool withheld;
  String? savedDismissed;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    db = MockJournalDb();
    settings = MockSettingsDb();
    updates = MockUpdateNotifications();
    logger = MockDomainLogger();
    updateStream = StreamController<Set<String>>.broadcast();
    flag = StreamController<bool>();
    withheld = false;
    savedDismissed = null;
    when(() => updates.updateStream).thenAnswer((_) => updateStream.stream);
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((invocation) async {
      final excluded = invocation.namedArguments[#excludeIds] as Set<String>;
      return [
        for (final note in [_note('a'), _note('b')])
          if (!excluded.contains(note.meta.id)) note,
      ];
    });
    when(
      () => settings.itemByKey(voiceNoteInboxDismissedKey),
    ).thenAnswer((_) async => savedDismissed);
    when(() => settings.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      savedDismissed = invocation.positionalArguments[1] as String;
      return 1;
    });
    addTearDown(updateStream.close);
    addTearDown(flag.close);
  });

  /// One container per test, listened to for its whole life, so the rebuild
  /// the flag's first value causes has a subscriber to settle for.
  ProviderContainer listen() {
    final container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(db),
        settingsDbProvider.overrideWithValue(settings),
        updateNotificationsProvider.overrideWithValue(updates),
        domainLoggerProvider.overrideWithValue(logger),
        voiceNoteInboxWithheldProvider.overrideWith((ref) => withheld),
        configFlagProvider(
          enableVoiceNoteInboxFlag,
        ).overrideWith((ref) => flag.stream),
      ],
    );
    addTearDown(container.dispose);
    container.listen(voiceNoteInboxProvider, (_, _) {});
    return container;
  }

  List<String>? ids(ProviderContainer container) => container
      .read(voiceNoteInboxProvider)
      .value
      ?.map((note) => note.meta.id)
      .toList();

  Future<T> atNow<T>(Future<T> Function() body) =>
      withClock(Clock.fixed(_now), body);

  test('offers nothing and reads nothing while the flag is off', () async {
    final container = listen();
    await pumpEventQueue();
    expect(ids(container), isEmpty);

    flag.add(false);
    await pumpEventQueue();
    updateStream.add({audioNotification});
    await pumpEventQueue();

    expect(ids(container), isEmpty);
    verifyNever(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    );
  });

  test('offers nothing and reads nothing while it is withheld, flag on or '
      'not', () async {
    withheld = true;
    final container = listen();
    flag.add(true);
    await pumpEventQueue();
    updateStream.add({audioNotification});
    await container.read(voiceNoteInboxProvider.notifier).refresh();

    expect(ids(container), isEmpty);
    verifyNever(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    );
  });

  test(
    'reads again when asked, with the window where the clock now is',
    () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();

      await withClock(
        Clock.fixed(DateTime(2026, 12, 30, 12)),
        () => container.read(voiceNoteInboxProvider.notifier).refresh(),
      );

      final cutoffs = verify(
        () => db.getUnlinkedAudioSince(
          captureAny(),
          limit: any(named: 'limit'),
          excludeIds: any(named: 'excludeIds'),
        ),
      ).captured;
      expect(cutoffs.last, DateTime(2026, 12, 16, 12));
    },
  );

  test('asked to read again, drops a listed note already past the window '
      'before the read answers', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();
    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);

    // The notes are from 20 December; by 4 January they are too old.
    final reading = withClock(
      Clock.fixed(DateTime(2027, 1, 4)),
      () => container.read(voiceNoteInboxProvider.notifier).refresh(),
    );
    expect(ids(container), isEmpty);

    slow.complete(const []);
    await reading;
    expect(ids(container), isEmpty);
  });

  test('a first read overtaken by a newer one does not land on top of '
      'it', () async {
    final first = Completer<List<JournalAudio>>();
    var reads = 0;
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) {
      reads++;
      return reads == 1 ? first.future : Future.syncValue([_note('newer')]);
    });
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    // A change arrives while the first read is still out, and is answered.
    updateStream.add({linkNotification});
    await pumpEventQueue();
    first.complete([_note('older')]);
    await pumpEventQueue();

    expect(ids(container), ['newer']);
  });

  test('offers the last two weeks of unlinked recordings', () async {
    await atNow(() async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();

      expect(ids(container), ['a', 'b']);
      // Every argument captured and compared by value, so a mismatch names
      // the one that differs.
      final asked = verify(
        () => db.getUnlinkedAudioSince(
          captureAny(),
          limit: captureAny(named: 'limit'),
          excludeIds: captureAny(named: 'excludeIds'),
        ),
      ).captured;
      expect(asked, [DateTime(2026, 12, 9, 12), voiceNoteInboxLimit, isEmpty]);
    });
  });

  test('asks the journal to leave the dismissed notes out', () async {
    savedDismissed = jsonEncode(['a', 'gone-long-ago', 7]);
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    expect(ids(container), ['b']);
    // Left out by the query, so the limit still buys a full list.
    verify(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: voiceNoteInboxLimit,
        excludeIds: {'a', 'gone-long-ago'},
      ),
    ).called(1);
  });

  test('shows every note when the dismissed list cannot be read', () async {
    savedDismissed = 'not json';
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    expect(ids(container), ['a', 'b']);
  });

  test('reads again when a recording, a link or the private switch '
      'changes, and not for anything else', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();
    clearInteractions(db);

    updateStream.add({taskNotification, 'some-entry-id'});
    await pumpEventQueue();
    verifyNever(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    );

    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) async => [_note('b')]);
    for (final token in [
      audioNotification,
      linkNotification,
      privateToggleNotification,
    ]) {
      updateStream.add({token, 'some-entry-id'});
      await pumpEventQueue();
    }

    verify(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).called(3);
    expect(ids(container), ['b']);
  });

  test('drops private notes at once when the private switch flips, ahead '
      'of the read', () async {
    final private = _note('secret');
    final shown = [
      private.copyWith(meta: private.meta.copyWith(private: true)),
      _note('open'),
    ];
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) async => shown);
    final container = listen();
    flag.add(true);
    await pumpEventQueue();
    expect(ids(container), ['secret', 'open']);

    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);
    updateStream.add({privateToggleNotification});
    await pumpEventQueue();

    // The read is still out; the private one is already gone.
    expect(ids(container), ['open']);
    slow.complete([_note('open')]);
    await pumpEventQueue();
    expect(ids(container), ['open']);
  });

  test('a note something now holds leaves at once, and a read begun before '
      'cannot bring it back', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    final before = Completer<List<JournalAudio>>();
    var reads = 0;
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) {
      reads++;
      return reads == 1 ? before.future : Future.syncValue([_note('b')]);
    });
    // A read is out, begun before the link was written.
    updateStream.add({audioNotification});
    await pumpEventQueue();

    final settled = container.read(voiceNoteInboxProvider.notifier).held('a');
    expect(ids(container), ['b']);
    await settled;
    before.complete([_note('a'), _note('b')]);
    await pumpEventQueue();

    expect(ids(container), ['b']);
  });

  test('a read under way when the flag goes off does not bring notes '
      'back', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);
    updateStream.add({audioNotification});
    await pumpEventQueue();
    flag.add(false);
    await pumpEventQueue();
    expect(ids(container), isEmpty);

    slow.complete([_note('late')]);
    await pumpEventQueue();
    expect(ids(container), isEmpty);
  });

  test('a slow earlier read never overwrites a later one', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);
    updateStream.add({audioNotification});
    await pumpEventQueue();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) async => [_note('fresh')]);
    updateStream.add({audioNotification});
    await pumpEventQueue();
    expect(ids(container), ['fresh']);

    slow.complete([_note('stale')]);
    await pumpEventQueue();
    expect(ids(container), ['fresh']);
  });

  test('a failed re-read surfaces as an error, and only the latest', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);
    updateStream.add({audioNotification});
    await pumpEventQueue();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) async => throw StateError('db gone'));
    updateStream.add({audioNotification});
    await pumpEventQueue();

    final failed = container.read(voiceNoteInboxProvider);
    expect(failed.hasError, isTrue);
    expect(failed.error, isA<StateError>());
    // The notes read before the failure stay: the bell draws from `.value`,
    // so its rows and its dot do not go when a re-read fails.
    expect(failed.value?.map((note) => note.meta.id), ['a', 'b']);

    // The overtaken read fails too, and is not what the bell reports.
    slow.completeError(StateError('older failure'));
    await pumpEventQueue();
    expect(
      container.read(voiceNoteInboxProvider).error.toString(),
      contains('db gone'),
    );
  });

  group('dismiss', () {
    test('takes the note out at once and remembers it', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();

      final gate = Completer<int>();
      when(() => settings.saveSettingsItem(any(), any())).thenAnswer((
        invocation,
      ) {
        savedDismissed = invocation.positionalArguments[1] as String;
        return gate.future;
      });
      final dismissing = container
          .read(voiceNoteInboxProvider.notifier)
          .dismiss('a');
      // Gone before the write has finished.
      expect(ids(container), ['b']);

      gate.complete(1);
      await dismissing;
      expect(jsonDecode(savedDismissed!), ['a']);
      expect(ids(container), ['b']);
    });

    test('keeps the newest ids, each once, up to the cap', () async {
      savedDismissed = jsonEncode([
        'a',
        for (var i = 0; i < voiceNoteInboxDismissedCap - 1; i++) 'old$i',
      ]);
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final inbox = container.read(voiceNoteInboxProvider.notifier);

      // Already known: moves to the newest end, nothing falls off.
      await inbox.dismiss('a');
      var saved = (jsonDecode(savedDismissed!) as List).cast<String>();
      expect(saved, hasLength(voiceNoteInboxDismissedCap));
      expect(saved.first, 'old0');
      expect(saved.last, 'a');

      // One more than fits: the oldest falls off.
      await inbox.dismiss('b');
      saved = (jsonDecode(savedDismissed!) as List).cast<String>();
      expect(saved, hasLength(voiceNoteInboxDismissedCap));
      expect(saved.first, 'old1');
      expect(saved.sublist(saved.length - 2), ['a', 'b']);
    });

    test('a re-read while the dismissal is being saved leaves the note '
        'out', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final saving = Completer<int>();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((invocation) {
        final value = invocation.positionalArguments[1] as String;
        return saving.future.then((rows) {
          savedDismissed = value;
          return rows;
        });
      });
      final inbox = container.read(voiceNoteInboxProvider.notifier);

      final dismissal = inbox.dismiss('a');
      await pumpEventQueue();
      // Not saved yet: a change in the journal has the list read again.
      updateStream.add({audioNotification});
      await pumpEventQueue();
      expect(ids(container), ['b']);

      saving.complete(1);
      await dismissal;
      expect(ids(container), ['b']);
    });

    test('a read already out when the note is dismissed does not bring it '
        'back', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final out = Completer<List<JournalAudio>>();
      when(
        () => db.getUnlinkedAudioSince(
          any(),
          limit: any(named: 'limit'),
          excludeIds: any(named: 'excludeIds'),
        ),
      ).thenAnswer((_) => out.future);
      final saving = Completer<int>();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) => saving.future);

      // The query leaves before the dismissal, so it excludes nothing.
      updateStream.add({audioNotification});
      await pumpEventQueue();
      final inbox = container.read(voiceNoteInboxProvider.notifier);
      final dismissal = inbox.dismiss('a').catchError((_) {});
      await pumpEventQueue();
      out.complete([_note('a'), _note('b')]);
      await pumpEventQueue();

      expect(ids(container), ['b']);
      saving.complete(1);
      await dismissal;
    });

    test('saved after the flag went off, it does not bring the notes '
        'back', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final saving = Completer<int>();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) => saving.future);
      final inbox = container.read(voiceNoteInboxProvider.notifier);

      final dismissal = inbox.dismiss('a');
      await pumpEventQueue();
      flag.add(false);
      await pumpEventQueue();
      expect(ids(container), isEmpty);

      saving.complete(1);
      await dismissal;
      await pumpEventQueue();
      expect(ids(container), isEmpty);
    });

    test('the next save does not wait for the read that follows the '
        'first', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final inbox = container.read(voiceNoteInboxProvider.notifier);
      final reading = Completer<List<JournalAudio>>();
      when(
        () => db.getUnlinkedAudioSince(
          any(),
          limit: any(named: 'limit'),
          excludeIds: any(named: 'excludeIds'),
        ),
      ).thenAnswer((_) => reading.future);

      final first = inbox.dismiss('a');
      final second = inbox.dismiss('b');
      await pumpEventQueue();

      // Both are saved while the read after the first is still out.
      expect(jsonDecode(savedDismissed!), ['a', 'b']);
      reading.complete(const []);
      await Future.wait([first, second]);
    });

    test('two in a row both stick', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      final inbox = container.read(voiceNoteInboxProvider.notifier);

      // Not awaited one by one: the second starts while the first is still
      // reading the stored list.
      await Future.wait([inbox.dismiss('a'), inbox.dismiss('b')]);

      expect(jsonDecode(savedDismissed!), ['a', 'b']);
      expect(ids(container), isEmpty);
    });

    test('a failed write brings the note back and is reported', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => throw StateError('disk full'));
      final inbox = container.read(voiceNoteInboxProvider.notifier);

      await expectLater(inbox.dismiss('a'), throwsStateError);
      expect(ids(container), ['a', 'b']);
      // Callers keep quiet about it, so the inbox is what records it.
      verify(
        () => logger.error(
          LogDomain.notifications,
          any<Object>(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'voiceNoteInbox',
          message: any(named: 'message'),
        ),
      ).called(1);

      // The next change is not held up by the failed one.
      when(() => settings.saveSettingsItem(any(), any())).thenAnswer((
        invocation,
      ) async {
        savedDismissed = invocation.positionalArguments[1] as String;
        return 1;
      });
      await inbox.dismiss('b');
      expect(jsonDecode(savedDismissed!), ['b']);
      expect(ids(container), ['a']);
    });

    test('can be taken back, and the note is offered again', () async {
      savedDismissed = jsonEncode(['x', 'a']);
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      expect(ids(container), ['b']);

      await container.read(voiceNoteInboxProvider.notifier).restore('a');

      expect(jsonDecode(savedDismissed!), ['x']);
      expect(ids(container), ['a', 'b']);
    });

    test('still remembers the note when asked before the first read', () async {
      final container = listen();
      expect(container.read(voiceNoteInboxProvider).hasValue, isFalse);

      await container.read(voiceNoteInboxProvider.notifier).dismiss('a');

      // Saved, though nothing is listed yet; the first read leaves it out.
      expect(jsonDecode(savedDismissed!), ['a']);
      flag.add(true);
      await pumpEventQueue();
      expect(ids(container), ['b']);
    });

    test('finishes quietly when the bell is gone before the write', () async {
      final container = listen();
      flag.add(true);
      await pumpEventQueue();
      clearInteractions(db);

      final gate = Completer<int>();
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) => gate.future);
      final dismissing = container
          .read(voiceNoteInboxProvider.notifier)
          .dismiss('a');
      await pumpEventQueue();
      container.dispose();
      gate.complete(1);

      await expectLater(dismissing, completes);
      verifyNever(
        () => db.getUnlinkedAudioSince(
          any(),
          limit: any(named: 'limit'),
          excludeIds: any(named: 'excludeIds'),
        ),
      );
    });
  });

  test('a read that lands after the bell is gone is dropped', () async {
    final container = listen();
    flag.add(true);
    await pumpEventQueue();

    final slow = Completer<List<JournalAudio>>();
    when(
      () => db.getUnlinkedAudioSince(
        any(),
        limit: any(named: 'limit'),
        excludeIds: any(named: 'excludeIds'),
      ),
    ).thenAnswer((_) => slow.future);
    updateStream.add({audioNotification});
    await pumpEventQueue();
    container.dispose();

    slow.complete([_note('late')]);
    await expectLater(pumpEventQueue(), completes);
  });
}
