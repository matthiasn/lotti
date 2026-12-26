import 'dart:async';

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/sync/state/conflict_page_controller.dart';
import 'package:lotti/features/sync/state/synced_audio_inference_providers.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_route.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflicts_page.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_passage.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/merged_entry_card.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fallbacks.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';
import '../../widgets/conflicts/conflict_test_entities.dart';

const _id = 'e1';
const _phone = Size(390, 844);
const _desktop = Size(1200, 900);
final _newer = DateTime(2024, 3, 15, 10, 5);

/// A note of this phone ('own'), edited after the Mac's.
final JournalEntity _here = entryOf(
  text: 'Seal hatch one',
  starred: true,
  updatedAt: _newer,
  vectorClock: const VectorClock({'own': 2, 'mac': 1}),
);
final JournalEntity _there = entryOf(
  text: 'Seal hatch two',
  vectorClock: const VectorClock({'own': 1, 'mac': 2}),
);

/// A second open version: the text of [_there], private besides.
final JournalEntity _third = entryOf(
  text: 'Seal hatch two',
  private: true,
  updatedAt: DateTime(2024, 3, 15, 9, 50),
  vectorClock: const VectorClock({'own': 1, 'mac': 1, 'console': 1}),
);

JournalEntity _deleted(JournalEntity entity) => entity.copyWith(
  meta: entity.meta.copyWith(deletedAt: entity.meta.updatedAt),
);

/// A note with [lines] lines, the last of them [end].
JournalEntity _long(JournalEntity entity, int lines, String end) =>
    entity.copyWith(
      entryText: EntryText(
        plainText: [
          for (var i = 0; i < lines; i++) 'Line $i of the log',
          end,
        ].join('\n'),
      ),
    );

class _Bench {
  new({required this.stored});

  final db = MockJournalDb();
  final persistence = MockPersistenceLogic();
  final checklists = MockChecklistRepository();
  final delegate = MockBeamerDelegate();
  final rows = StreamController<List<Conflict>>.broadcast();
  final written = <JournalEntity>[];

  JournalEntity? stored;

  /// The entries of the open conflicts, in the order of the list.
  List<String> open = const [_id];

  /// The entry's rows once a save is made; by default none when it applied,
  /// and the ones shown when it was refused.
  List<Conflict>? after;
  var _rowsNow = const <Conflict>[];
  Future<bool> Function()? onWrite;

  String get beamedTo =>
      verify(() => delegate.beamToReplacementNamed(captureAny()))
              .captured
              .single
          as String;

  Future<void> show(
    WidgetTester tester,
    List<Conflict> conflicts, {
    Size size = _phone,
    double textScale = 1,
    Stream<List<SyncNodeProfile>>? nodes,
    SettledConflict? settled,
    bool settles = true,
    double keyboard = 0,
  }) async {
    when(
      () => db.journalEntityByIdIncludingDeleted(any()),
    ).thenAnswer((_) async => stored);
    when(() => db.watchConflictById(any())).thenAnswer((_) => rows.stream);
    when(() => db.conflictsForEntry(any()))
        .thenAnswer((_) async => after ?? _rowsNow);
    _rowsNow = conflicts;
    when(() => db.watchConflicts(ConflictStatus.unresolved)).thenAnswer(
      (_) => Stream.value([
        for (final id in open)
          conflictOf(
            _there.copyWith(meta: _there.meta.copyWith(id: id)),
          ),
      ]),
    );
    Future<bool> write(Invocation invocation) async {
      written.add(invocation.positionalArguments.first as JournalEntity);
      final applied = await onWrite?.call() ?? true;
      if (applied) _rowsNow = const [];
      return applied;
    }

    when(
      () => persistence.updateJournalEntity(
        any(),
        any(),
        precondition: any(named: 'precondition'),
        keepStoredLabels: false,
      ),
    ).thenAnswer(write);
    when(() => checklists.resolveConflict(any(), any())).thenAnswer(write);
    final clocks = MockVectorClockService();
    when(clocks.getHost).thenAnswer((_) async => 'own');
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    final nav = MockNavService();
    when(() => nav.settingsDelegate).thenReturn(delegate);
    getIt
      ..registerSingleton<PersistenceLogic>(persistence)
      ..registerSingleton<NavService>(nav);
    addTearDown(() async {
      await rows.close();
      await getIt.reset();
    });

    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const ConflictDetailRoute(conflictId: _id),
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          viewInsets: EdgeInsets.only(bottom: keyboard),
        ),
        overrides: [
          journalDbProvider.overrideWithValue(db),
          vectorClockServiceProvider.overrideWithValue(clocks),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          navServiceProvider.overrideWithValue(nav),
          checklistRepositoryProvider.overrideWithValue(checklists),
          categoriesStreamProvider.overrideWith((ref) => Stream.value([])),
          labelsStreamProvider.overrideWith((ref) => Stream.value([])),
          knownSyncNodesProvider.overrideWith(
            (ref) =>
                nodes ??
                Stream.value([
                  SyncNodeProfile(
                    hostId: 'mac',
                    displayName: 'Penguin Mac',
                    platform: 'macos',
                    capabilities: const [],
                    updatedAt: DateTime(2024, 3, 15),
                  ),
                  SyncNodeProfile(
                    hostId: 'console',
                    displayName: 'Habitat Console',
                    platform: 'linux',
                    capabilities: const [],
                    updatedAt: DateTime(2024, 3, 15),
                  ),
                ]),
          ),
          if (settled != null)
            lastSettledConflictProvider.overrideWith(
              () => _Settled(settled),
            ),
        ],
      ),
    );
    rows.add(conflicts);
    // A loading page never settles: its indicator keeps turning.
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

class _Settled extends LastSettledConflict {
  new(this._settled);

  final SettledConflict _settled;

  @override
  SettledConflict? build() => _settled;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(DesignSystemButton, label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// The other value whose screen reader label holds [text].
Finder _swap(String text) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    ConflictSwapBlock(:final semanticsLabel) ||
    ConflictSwapPill(:final semanticsLabel) => semanticsLabel.contains(text),
    _ => false,
  },
);

/// The text of the entry on the card, not that of the other version.
Finder _shown(String text) => find.descendant(
  of: find.byType(MergedEntryCard),
  matching: find.byElementPredicate((element) {
    final widget = element.widget;
    return widget is RichText &&
        widget.text.toPlainText().trim() == text &&
        element.findAncestorWidgetOfExactType<ConflictSwapBlock>() == null;
  }),
);

/// The editor of the text, not a text drawn for reading.
final Finder _editor = find.byWidgetPredicate(
  (widget) => widget is QuillEditor && !widget.controller.readOnly,
);

QuillController _written(WidgetTester tester) =>
    tester.widget<QuillEditor>(_editor).controller;

String _text(WidgetTester tester) =>
    _written(tester).document.toPlainText().trimRight();

/// Types at the caret, as the keyboard does.
Future<void> _type(WidgetTester tester, String text) async {
  final controller = _written(tester);
  final at = controller.selection.extentOffset;
  controller.replaceText(
    at,
    0,
    text,
    TextSelection.collapsed(offset: at + text.length),
  );
  await _settle(tester);
}

/// The caret of an open editor blinks for ever: nothing settles.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

DesignSystemToast _toast(WidgetTester tester) =>
    tester.widget(find.byType(DesignSystemToast));

void main() {
  setUpAll(registerAllFallbackValues);
  setUp(() {
    final (isMobile, isMacOS) = (platform.isMobile, platform.isMacOS);
    platform.isMobile = true;
    platform.isMacOS = false;
    addTearDown(() {
      platform.isMobile = isMobile;
      platform.isMacOS = isMacOS;
    });
  });

  group('while there is nothing to decide on', () {
    testWidgets('an entry without a conflict says so', (tester) async {
      await _Bench(stored: _here).show(tester, const []);
      expect(find.text('Conflict not found'), findsOneWidget);
    });

    testWidgets('a stream or a read that fails says why', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, const []);
      bench.rows.addError(StateError('disk gone'));
      await tester.pumpAndSettle();
      expect(find.textContaining('disk gone'), findsOneWidget);
    });

    testWidgets('an entry the journal does not hold is said to be missing', (
      tester,
    ) async {
      await _Bench(stored: null).show(tester, [conflictOf(_there)]);
      expect(find.text('Entry not found'), findsOneWidget);
    });

    testWidgets('the entry waits for the names of the devices, whose length '
        'moves its parts', (tester) async {
      final nodes = StreamController<List<SyncNodeProfile>>();
      addTearDown(nodes.close);
      final bench = _Bench(stored: _here);
      await bench.show(
        tester,
        [conflictOf(_there)],
        nodes: nodes.stream,
        settles: false,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(MergedEntryCard), findsNothing);

      nodes.add(const []);
      await tester.pumpAndSettle();
      expect(find.byType(MergedEntryCard), findsOneWidget);
      // A device no profile names.
      expect(find.text('Another device'), findsWidgets);
    });
  });

  group('two edits', () {
    testWidgets('start on the newest version, and a tap swaps in a part', (
      tester,
    ) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);

      expect(_shown('Seal hatch one'), findsOneWidget);
      expect(find.text('Both parts from this phone'), findsOneWidget);

      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(
        find.text('1 from this phone, 1 from Penguin Mac'),
        findsOneWidget,
      );

      await _tap(tester, 'Save entry');
      final written = bench.written.single;
      expect(written.entryText?.plainText, 'Seal hatch two');
      expect(written.meta.starred, isTrue);
      expect(
        written.meta.vectorClock,
        const VectorClock({'own': 2, 'mac': 2}),
      );
    });

    testWidgets('a chip puts every part on its version', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);

      await tester.tap(find.widgetWithText(DesignSystemChip, 'Penguin Mac'));
      await tester.pumpAndSettle();

      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(find.text('Both parts from Penguin Mac'), findsOneWidget);
      await _tap(tester, 'Save entry');
      expect(bench.written.single.meta.starred, isNot(isTrue));
    });

    testWidgets('a screen reader hears the part, the other value and its '
        'device', (tester) async {
      final semantics = tester.ensureSemantics();
      await _Bench(stored: _here).show(tester, [conflictOf(_there)]);

      expect(
        find.bySemanticsLabel('Use text Seal hatch two from Penguin Mac'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Use starred .* from Penguin Mac')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('cannot be saved before every difference was on screen', (
      tester,
    ) async {
      // One passage, taller than the screen.
      JournalEntity log(JournalEntity entity, String end) => entity.copyWith(
        entryText: EntryText(
          plainText: '${'Sealed and logged once more. ' * 80}$end',
        ),
      );
      final bench = _Bench(stored: log(_here, 'hatch one'));
      await bench.show(tester, [conflictOf(log(_there, 'hatch two'))]);

      expect(find.text('1 more difference to look at'), findsOneWidget);
      expect(find.text('Save entry'), findsNothing);

      // Through a text longer than the screen, a screen at a time.
      var steps = 0;
      while (find.text('Show next difference').evaluate().isNotEmpty) {
        await _tap(tester, 'Show next difference');
        await tester.pumpAndSettle();
        expect(++steps, lessThan(12));
      }
      expect(steps, greaterThan(1));
      expect(find.text('Save entry'), findsOneWidget);
      expect(bench.written, isEmpty);
    });

    testWidgets('a task is saved as a task', (tester) async {
      Task version(String title, Map<String, int> clock) {
        final task = taskOf(title: title, vectorClock: VectorClock(clock));
        return task.copyWith(meta: task.meta.copyWith(id: _id)) as Task;
      }

      final bench = _Bench(stored: version('Mine', {'own': 2, 'mac': 1}));
      await bench.show(tester, [
        conflictOf(version('Theirs', {'own': 1, 'mac': 2})),
      ]);
      await _tap(tester, 'Save task');
      expect(bench.written, hasLength(1));
    });

    testWidgets('a checklist is written through its repository', (
      tester,
    ) async {
      final (checklist, _) = entriesOfEveryType['Checklist']!;
      JournalEntity version(String title, Map<String, int> clock) {
        final entity = withTitle(checklist, title);
        return entity.copyWith(
          meta: entity.meta.copyWith(id: _id, vectorClock: VectorClock(clock)),
        );
      }

      final bench = _Bench(stored: version('Mine', {'own': 2, 'mac': 1}));
      await bench.show(tester, [
        conflictOf(version('Theirs', {'own': 1, 'mac': 2})),
      ]);
      await _tap(tester, 'Save entry');
      verify(
        () => bench.checklists.resolveConflict(any(), any()),
      ).called(1);
    });

    testWidgets('two devices of one name are told apart by their time', (
      tester,
    ) async {
      final bench = _Bench(
        stored: _here.copyWith(
          meta: _here.meta.copyWith(
            vectorClock: const VectorClock({'x': 2, 'y': 1}),
          ),
        ),
      );
      await bench.show(tester, [
        conflictOf(
          _there.copyWith(
            meta: _there.meta.copyWith(
              vectorClock: const VectorClock({'x': 1, 'y': 2}),
            ),
          ),
        ),
      ]);

      for (final time in ['10:05', '10:00']) {
        expect(
          find.descendant(
            of: find.byType(DesignSystemChip),
            matching: find.textContaining(RegExp('Another device, .*$time')),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('a goal is said to follow its coach', (tester) async {
      final goal = entriesOfEveryType['Goal']!.$1 as GoalEntry;
      GoalEntry of(String statement, Map<String, int> clock) => goal.copyWith(
        meta: goal.meta.copyWith(id: _id, vectorClock: VectorClock(clock)),
        data: goal.data.copyWith(statement: statement),
      );
      await _Bench(stored: of('Swim', {'own': 2, 'mac': 1})).show(tester, [
        conflictOf(of('Swim daily', {'own': 1, 'mac': 2})),
      ]);

      expect(find.textContaining('coach decides'), findsOneWidget);
      expect(find.textContaining('follow the version'), findsNothing);
      expect(find.text('Save entry'), findsOneWidget);
    });

    testWidgets('details without a part of their own follow the version '
        'started from, and are said', (tester) async {
      await _Bench(stored: _here).show(tester, [
        conflictOf(
          _here.copyWith(
            meta: _there.meta.copyWith(
              starred: true,
              timezone: 'Europe/Berlin',
            ),
          ),
        ),
      ]);

      expect(
        find.text(
          'Other details differ. They follow the version you start '
          'from.',
        ),
        findsOneWidget,
      );
      expect(find.text('Save entry'), findsOneWidget);
    });

    for (final (where, size) in [('a phone', _phone), ('a desk', _desktop)]) {
      testWidgets("an audio's length alone is shown once, on $where", (
        tester,
      ) async {
        await _Bench(
          stored:
              audioOf(
                duration: const Duration(seconds: 60),
              ).copyWith(
                meta: _there.meta.copyWith(vectorClock: _here.meta.vectorClock),
              ),
        ).show(tester, size: size, [
          conflictOf(
            audioOf(
              duration: const Duration(seconds: 90),
            ).copyWith(meta: _there.meta),
          ),
        ]);

        expect(tester.takeException(), isNull);
        expect(find.text('1:00'), findsOneWidget);
        expect(find.text('1:30'), findsOneWidget);
        expect(find.textContaining('follow the version'), findsNothing);
        expect(find.text('Save entry'), findsOneWidget);
      });
    }

    testWidgets('of two types offer the other one whole', (tester) async {
      final task = taskOf(title: 'Seal the hatch');
      final bench = _Bench(stored: _here);
      await bench.show(tester, [
        conflictOf(
          task.copyWith(
            meta: task.meta.copyWith(
              id: _id,
              vectorClock: const VectorClock({'own': 1, 'mac': 2}),
            ),
          ),
        ),
      ]);

      expect(_shown('Seal hatch one'), findsOneWidget);
      await tester.tap(_swap('Task: Seal the hatch'));
      await tester.pumpAndSettle();
      expect(_shown('Seal the hatch'), findsOneWidget);

      await _tap(tester, 'Save task');
      expect(bench.written.single, isA<Task>());
    });
  });

  testWidgets('beside enough room the other values stand next to the card', (
    tester,
  ) async {
    await _Bench(stored: _here).show(
      tester,
      [conflictOf(_there)],
      size: _desktop,
    );
    final text = tester.getRect(_shown('Seal hatch one'));
    final other = tester.getRect(_swap('Seal hatch two'));
    expect(other.left, greaterThan(text.right));
    expect(other.width, 304);

    await tester.binding.setSurfaceSize(
      const Size(conflictPageWideBreakpoint - 1, 900),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_swap('Seal hatch two')).top,
      greaterThan(tester.getRect(_shown('Seal hatch one')).top),
    );
  });

  testWidgets('large text on a small phone fits, each value on a line of its '
      'own', (tester) async {
    await _Bench(stored: _here).show(
      tester,
      [conflictOf(_there)],
      size: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(_swap('starred')).top,
      greaterThanOrEqualTo(tester.getRect(find.text('Starred')).bottom),
    );
  });

  group('versions that say the same', () {
    testWidgets('leave one button, to settle it', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [
        conflictOf(_here.copyWith(meta: _there.meta.copyWith(starred: true))),
      ]);

      expect(find.textContaining('say the same'), findsOneWidget);
      expect(find.byType(DesignSystemChip), findsNothing);
      await _tap(tester, 'Settle conflict');
      expect(bench.written.single.entryText?.plainText, 'Seal hatch one');
    });

    Checklist listing(
      String item,
      Map<String, int> clock, {
      String title = 'Packing',
    }) {
      final list = entriesOfEveryType['Checklist']!.$1 as Checklist;
      return list.copyWith(
        meta: list.meta.copyWith(id: _id, vectorClock: VectorClock(clock)),
        data: list.data.copyWith(title: title, linkedChecklistItems: [item]),
      );
    }

    testWidgets('but for the items they list: said once, and all are kept', (
      tester,
    ) async {
      final bench = _Bench(stored: listing('a', {'own': 2, 'mac': 1}));
      await bench.show(tester, [
        conflictOf(listing('b', {'own': 1, 'mac': 2})),
      ]);

      expect(find.textContaining('The lists differ'), findsOneWidget);
      expect(find.textContaining('say the same'), findsNothing);
      await _tap(tester, 'Settle conflict');
      final saved =
          verify(
                () => bench.checklists.resolveConflict(captureAny(), any()),
              ).captured.single
              as Checklist;
      expect(saved.data.linkedChecklistItems, unorderedEquals(['a', 'b']));
    });

    testWidgets('but for the items, beside a title to decide: said below', (
      tester,
    ) async {
      final bench = _Bench(stored: listing('a', {'own': 2, 'mac': 1}));
      await bench.show(tester, [
        conflictOf(listing('b', {'own': 1, 'mac': 2}, title: 'Cargo')),
      ]);

      expect(find.textContaining('The lists differ'), findsOneWidget);
      expect(find.textContaining('Edited on two devices'), findsOneWidget);
    });

    testWidgets('so do two deletions', (tester) async {
      final bench = _Bench(stored: _deleted(_here));
      await bench.show(tester, [conflictOf(_deleted(_there))]);

      expect(find.textContaining('Deleted on every device'), findsOneWidget);
      await _tap(tester, 'Settle conflict');
      expect(bench.written.single.isDeleted, isTrue);
    });
  });

  // ADR 0083: an edit that arrives after this device deleted the entry is a
  // conflict, like the deletion that arrives after an edit.
  group('a deletion against an edit', () {
    for (final (where, stored, incoming, lead, kept) in [
      (
        'made here',
        _deleted(_here),
        _there,
        RegExp('^Edited: Penguin Mac, .*10:00.*Deleted: This phone, .*10:05'),
        'Seal hatch two',
      ),
      (
        'made elsewhere',
        _here,
        _deleted(_there),
        RegExp('^Edited: This phone, .*10:05.*Deleted: Penguin Mac, .*10:00'),
        'Seal hatch one',
      ),
    ]) {
      testWidgets('$where shows the entry and who did what; the main button '
          'keeps it', (tester) async {
        final bench = _Bench(stored: stored);
        await bench.show(tester, [conflictOf(incoming)]);

        expect(find.textContaining(lead), findsOneWidget);
        expect(_shown(kept), findsOneWidget);
        await _tap(tester, 'Keep entry');
        expect(bench.written.single.isDeleted, isFalse);
        expect(bench.written.single.entryText?.plainText, kept);
      });

      testWidgets('$where can be made for all devices', (tester) async {
        final bench = _Bench(stored: stored);
        await bench.show(tester, [conflictOf(incoming)]);

        await _tap(tester, 'Delete on all devices');
        expect(bench.written.single.isDeleted, isTrue);
      });
    }
  });

  testWidgets('a resolved deletion shows the deleted entry, not the edit '
      'given up for it', (tester) async {
    await _Bench(stored: _deleted(_here)).show(tester, [
      conflictOf(_there, status: ConflictStatus.resolved),
    ]);

    expect(
      find.text('Already resolved. The entry was deleted.'),
      findsOneWidget,
    );
    expect(_shown('Seal hatch one'), findsOneWidget);
    expect(_shown('Seal hatch two'), findsNothing);
  });

  testWidgets('a resolved conflict is there to read only', (tester) async {
    final bench = _Bench(stored: _here);
    await bench.show(
      tester,
      [conflictOf(_there, status: ConflictStatus.resolved)],
      settled: (name: 'Another entry', isDeletion: false),
    );

    expect(find.textContaining('Already resolved'), findsOneWidget);
    expect(_shown('Seal hatch one'), findsOneWidget);
    expect(find.byType(DesignSystemButton), findsNothing);
    expect(find.byType(DesignSystemChip), findsNothing);
    expect(find.byIcon(LottiIcons.compare), findsNothing);
    expect(find.byTooltip('Next conflict'), findsNothing);
    expect(find.textContaining('Another entry'), findsNothing);
  });

  group('on through the list', () {
    testWidgets('a save opens the next conflict of the list, which names '
        'what was saved', (tester) async {
      final bench = _Bench(stored: _here)..open = ['x', _id, 'y'];
      await bench.show(tester, [conflictOf(_there)]);
      expect(find.text('2 of 3'), findsOneWidget);

      await _tap(tester, 'Save entry');

      expect(bench.beamedTo, conflictDetailPath('y'));
      expect(find.text('Saved: Seal hatch one'), findsOneWidget);
    });

    testWidgets('after the last of the list comes its first', (tester) async {
      final bench = _Bench(stored: _here)..open = ['x', _id];
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Save entry');
      expect(bench.beamedTo, conflictDetailPath('x'));
    });

    testWidgets('the only one leads back to the list', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_deleted(_there))]);
      expect(find.byTooltip('Next conflict'), findsNothing);

      await _tap(tester, 'Delete on all devices');

      expect(bench.beamedTo, conflictsPath);
      expect(find.text('Deleted: Seal hatch one'), findsOneWidget);
    });

    testWidgets('one can be left undecided, and the line about the last '
        'goes', (tester) async {
      final bench = _Bench(stored: _here)..open = [_id, 'y'];
      await bench.show(
        tester,
        [conflictOf(_there)],
        settled: (name: 'Water recycler', isDeletion: false),
      );
      expect(find.text('Saved: Water recycler'), findsOneWidget);

      await tester.tap(find.byTooltip('Next conflict'));
      await tester.pump();

      expect(bench.beamedTo, conflictDetailPath('y'));
      expect(find.text('Saved: Water recycler'), findsNothing);
      expect(bench.written, isEmpty);
    });

    testWidgets('Back leads to the list', (tester) async {
      final bench = _Bench(stored: _here)..open = ['x', _id];
      await bench.show(tester, [conflictOf(_there)]);
      await tester.tap(find.byType(BackWidget));
      expect(bench.beamedTo, conflictsPath);
    });

    // An entry can hold several concurrent versions, one row each (ADR 0092).
    testWidgets('the next open version of the entry comes before the next '
        'entry', (tester) async {
      final other = conflictOf(
        entryOf(
          text: 'Seal hatch three',
          vectorClock: const VectorClock({'own': 1, 'pad': 1}),
        ),
      );
      final first = conflictOf(_there);
      final bench = _Bench(stored: _here)
        ..open = [_id, 'y']
        ..after = [
          other,
          conflictOf(_there, status: ConflictStatus.resolved),
        ];
      await bench.show(tester, [other, first]);
      expect(_swap('Seal hatch two'), findsOneWidget);

      await _tap(tester, 'Save entry');
      await tester.pumpAndSettle();

      verifyNever(() => bench.delegate.beamToReplacementNamed(any()));
      expect(_swap('Seal hatch three'), findsOneWidget);
      expect(find.text('Saved: Seal hatch one'), findsOneWidget);
    });
  });

  group('the text', () {
    testWidgets('can be both, the shown one first, and one again', (
      tester,
    ) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);

      await _tap(tester, 'Use both texts');
      expect(_shown('Seal hatch one'), findsOneWidget);
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(_swap('Seal hatch two'), findsNothing);
      expect(find.textContaining('both texts'), findsOneWidget);

      await _tap(tester, 'Use one text');
      expect(_shown('Seal hatch one'), findsOneWidget);
      expect(_swap('Seal hatch two'), findsOneWidget);

      await _tap(tester, 'Use both texts');
      await _tap(tester, 'Save entry');
      expect(
        bench.written.single.entryText?.plainText,
        'Seal hatch one\n\nSeal hatch two\n',
      );
    });

    testWidgets('can be written: typed, the other version added, and then '
        'replaced by either', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      expect(_text(tester), 'Seal hatch one');
      expect(find.text('Use both texts'), findsNothing);
      expect(
        find.textContaining('Add to your text, Penguin Mac'),
        findsOneWidget,
      );

      await _type(tester, ' today');
      await tester.tap(_swap('Seal hatch two'));
      await _settle(tester);
      expect(_text(tester), 'Seal hatch one today\n\nSeal hatch two');
      // Typing goes on where the added text ends.
      await _type(tester, '!');
      expect(_text(tester), endsWith('Seal hatch two!'));

      await _tap(tester, 'Done');
      await tester.pumpAndSettle();
      expect(_editor, findsNothing);
      expect(_shown('Seal hatch one today'), findsOneWidget);
      expect(_shown('Seal hatch two!'), findsOneWidget);
      expect(find.text('Edited by you'), findsOneWidget);
      expect(find.textContaining('1 edited by you'), findsOneWidget);
      expect(_swap('Seal hatch one'), findsOneWidget);
      expect(_swap('Seal hatch two'), findsOneWidget);

      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(find.text('Edited by you'), findsNothing);
    });

    testWidgets('is saved as written, with the editor still open', (
      tester,
    ) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, ' today');
      await _tap(tester, 'Save entry');

      expect(
        bench.written.single.entryText?.plainText,
        'Seal hatch one today\n',
      );
      expect(bench.beamedTo, conflictsPath);
    });

    testWidgets('stays in the editor when a save is refused', (tester) async {
      final bench = _Bench(stored: _here)..onWrite = () async => false;
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, ' today');
      bench.onWrite = () async {
        bench.stored = _here.copyWith(
          meta: _here.meta.copyWith(
            private: true,
            vectorClock: const VectorClock({'own': 3, 'mac': 1}),
          ),
        );
        return false;
      };
      await _tap(tester, 'Save entry');
      await _settle(tester);

      expect(_text(tester), 'Seal hatch one today');
      await _type(tester, ', again');
      bench.onWrite = null;
      await _tap(tester, 'Save entry');
      expect(
        bench.written.last.entryText?.plainText,
        'Seal hatch one today, again\n',
      );
      expect(bench.written.last.meta.private, isTrue);
    });

    testWidgets('leaves an editor nothing was typed in when it changed on '
        'this device meanwhile', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      bench.onWrite = () async {
        bench.stored = _here.copyWith(
          meta: _here.meta.copyWith(
            vectorClock: const VectorClock({'own': 3, 'mac': 1}),
          ),
          entryText: const EntryText(plainText: 'Seal hatch nine'),
        );
        return false;
      };
      await _tap(tester, 'Save entry');
      await tester.pumpAndSettle();
      expect(_editor, findsNothing);
      expect(_shown('Seal hatch nine'), findsOneWidget);

      await _tap(tester, 'Edit text');
      await _settle(tester);
      expect(_text(tester), 'Seal hatch nine');
      // What the user wrote is kept over any change.
      await _type(tester, ' and ten');
      bench.onWrite = () async {
        bench.stored = _here.copyWith(
          meta: _here.meta.copyWith(
            vectorClock: const VectorClock({'own': 4, 'mac': 1}),
          ),
        );
        return false;
      };
      await _tap(tester, 'Save entry');
      await _settle(tester);
      expect(_text(tester), 'Seal hatch nine and ten');
    });

    testWidgets('keeps its buttons during a save, and none does '
        'anything', (tester) async {
      final bench = _Bench(stored: _here);
      final written = Completer<bool>();
      bench.onWrite = () => written.future;
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Save entry');
      await _tap(tester, 'Edit text');
      await _tap(tester, 'Use both texts');
      expect(_editor, findsNothing);
      expect(_swap('Seal hatch two'), findsOneWidget);
      written.complete(false);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      final again = Completer<bool>();
      bench.onWrite = () => again.future;
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, ' today');
      await _tap(tester, 'Save entry');
      await tester.tap(_swap('Seal hatch two'));
      await _settle(tester);
      again.complete(false);
      await _settle(tester);
      expect(_text(tester), 'Seal hatch one today');
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('starting from a version closes the editor and drops what '
        'was written', (tester) async {
      await _Bench(stored: _here).show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, ' today');

      await tester.ensureVisible(
        find.widgetWithText(DesignSystemChip, 'Penguin Mac'),
      );
      await tester.tap(find.widgetWithText(DesignSystemChip, 'Penguin Mac'));
      await tester.pumpAndSettle();
      expect(_editor, findsNothing);
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(find.text('Edited by you'), findsNothing);
    });

    testWidgets('the editor closes when another version of the entry comes '
        'up', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      bench.rows.add([
        conflictOf(
          entryOf(
            text: 'Seal hatch three',
            vectorClock: const VectorClock({'own': 1, 'ipad': 1}),
          ),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(_editor, findsNothing);
      expect(_swap('Seal hatch three'), findsOneWidget);
    });

    testWidgets('a formatting sheet still open on a closed editor changes '
        'nothing', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, ' today');
      await tester.tap(find.byTooltip('More formatting'));
      await _settle(tester);
      bench.rows.add([
        conflictOf(
          entryOf(
            text: 'Seal hatch three',
            vectorClock: const VectorClock({'own': 1, 'ipad': 1}),
          ),
        ),
      ]);
      await _settle(tester);
      expect(_editor, findsNothing);

      await tester.tap(find.byTooltip('Insert divider'));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(_shown('Seal hatch one'), findsOneWidget);
      expect(find.text('Edited by you'), findsNothing);
    });

    testWidgets('can be written on a small phone with the keyboard open: the '
        'caret stays above it', (tester) async {
      const size = Size(320, 640);
      const keyboard = 280.0;
      await _Bench(stored: _long(_here, 20, 'Seal hatch one')).show(
        tester,
        [conflictOf(_long(_there, 20, 'Seal hatch two'))],
        size: size,
        keyboard: keyboard,
      );
      await tester.ensureVisible(find.text('Edit text'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Edit text');
      await _settle(tester);
      await _type(tester, '\nand bolt it\nand paint it\nand log it');

      expect(tester.takeException(), isNull);
      final render = tester
          .state<QuillRawEditorState>(find.byType(QuillRawEditor).first)
          .renderEditor;
      final caret = render.localToGlobal(
        render
            .getLocalRectForCaret(_written(tester).selection.extent)
            .bottomLeft,
      );
      expect(caret.dy, lessThanOrEqualTo(size.height - keyboard));
      expect(caret.dy, greaterThan(kToolbarHeight));
    });

    testWidgets('is not up for writing once the conflict is settled, or when '
        'the versions differ elsewhere', (tester) async {
      for (final conflict in [
        conflictOf(_there, status: ConflictStatus.resolved),
        conflictOf(_there.copyWith(entryText: _here.entryText)),
      ]) {
        await _Bench(stored: _here).show(tester, [conflict]);
        expect(find.text('Edit text'), findsNothing);
        expect(find.text('Use both texts'), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await getIt.reset();
      }
    });
  });

  group('a long text', () {
    JournalEntity noteOf(JournalEntity entity, {required bool isLonger}) {
      final lines = [for (var i = 0; i < 80; i++) 'Line $i of the log'];
      if (isLonger) {
        lines
          ..[2] = 'Line 2 of the ring log'
          // Where neither end of the text shows it.
          ..insert(40, 'Krill called');
      }
      return entity.copyWith(
        entryText: EntryText(plainText: lines.join('\n')),
      );
    }

    final mine = noteOf(_here, isLonger: false);
    final theirs = noteOf(_there, isLonger: true);

    testWidgets('leads from difference to difference, past all that is the '
        'same, and takes over a passage with one tap', (tester) async {
      final bench = _Bench(stored: mine);
      await bench.show(tester, [conflictOf(theirs)]);
      expect(find.text('1 more difference to look at'), findsOneWidget);

      await _tap(tester, 'Show next difference');
      await tester.pumpAndSettle();
      expect(find.text('All 3 parts from this phone'), findsOneWidget);

      await tester.tap(_swap('Krill called'));
      await tester.pumpAndSettle();
      expect(_shown('Krill called'), findsOneWidget);
      expect(
        find.text('2 from this phone, 1 from Penguin Mac'),
        findsOneWidget,
      );

      await _tap(tester, 'Save entry');
      final lines = bench.written.single.entryText!.plainText.split('\n');
      expect(lines[2], 'Line 2 of the log');
      expect(lines[40], 'Krill called');
      expect(lines, hasLength(82));
    });

    testWidgets('is edited from the passages chosen, which ends the choice', (
      tester,
    ) async {
      await _Bench(stored: mine).show(tester, [conflictOf(theirs)]);
      await tester.tap(_swap('ring log'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Edit text'));
      await _tap(tester, 'Edit text');
      await _settle(tester);
      expect(_text(tester), contains('Line 2 of the ring log'));
      expect(_text(tester), isNot(contains('Krill called')));

      await _type(tester, ' Closed.');
      await tester.ensureVisible(find.text('Done'));
      await tester.pump();
      await _tap(tester, 'Done');
      await tester.pumpAndSettle();
      expect(find.text('Edited by you'), findsOneWidget);
      expect(find.byType(ConflictOtherPassage), findsNothing);
    });

    testWidgets('shows the way to the text while the editor is open on it', (
      tester,
    ) async {
      final bench = _Bench(stored: noteOf(_here, isLonger: false));
      await bench.show(tester, [conflictOf(theirs)]);
      await tester.ensureVisible(find.text('Edit text'));
      await tester.pump();
      await _tap(tester, 'Edit text');
      await _settle(tester);
      expect(find.text('1 more difference to look at'), findsOneWidget);

      var steps = 0;
      while (find.text('Show next difference').evaluate().isNotEmpty) {
        await _tap(tester, 'Show next difference');
        await _settle(tester);
        expect(++steps, lessThan(12));
      }
      expect(find.text('Save entry'), findsOneWidget);
    });
  });

  group('several open versions', () {
    testWidgets('are shown at once and settled by one save, whose clock covers '
        'them all', (tester) async {
      final bench = _Bench(stored: _here);
      // The rows come newest first.
      await bench.show(tester, [conflictOf(_there), conflictOf(_third)]);

      expect(find.textContaining('Edited on 3 devices.'), findsOneWidget);
      for (final device in ['This phone', 'Penguin Mac', 'Habitat Console']) {
        expect(
          find.widgetWithText(DesignSystemChip, device),
          findsOneWidget,
          reason: device,
        );
      }
      expect(find.textContaining('the same on all'), findsOneWidget);

      // One value of two devices, and one only the console has.
      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_swap('Use private Yes'));
      await tester.tap(_swap('Use private Yes'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Save entry');

      final saved = bench.written.single;
      expect(saved.entryText?.plainText, 'Seal hatch two');
      expect(saved.meta.private, isTrue);
      expect(saved.meta.starred, isTrue);
      expect(
        saved.meta.vectorClock,
        const VectorClock({'own': 2, 'mac': 2, 'console': 1}),
      );
      expect(bench.beamedTo, conflictsPath);
    });

    testWidgets('one of them a deletion: first whether to keep the entry, '
        'then the parts of the others', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [
        conflictOf(_there),
        conflictOf(_deleted(_third)),
      ]);

      expect(
        find.textContaining(
          RegExp('^Edited: .*Penguin Mac.*Deleted: Habitat Console'),
        ),
        findsOneWidget,
      );
      expect(find.byType(ConflictSwapBlock), findsNothing);
      await _tap(tester, 'Keep entry');
      await tester.pumpAndSettle();
      expect(bench.written, isEmpty);
      expect(find.textContaining('Edited on two devices.'), findsOneWidget);

      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Save entry');
      final saved = bench.written.single;
      expect(saved.isDeleted, isFalse);
      expect(saved.entryText?.plainText, 'Seal hatch two');
      expect(
        saved.meta.vectorClock,
        const VectorClock({'own': 2, 'mac': 2, 'console': 1}),
      );
    });

    // `JournalReplicationUnshown.cfg`, RefuseUnshown.
    testWidgets('one that came in unseen stops the save, is named and shown, '
        'and the choices stay', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      bench
        ..after = [conflictOf(_third), conflictOf(_there)]
        ..onWrite = () async => false;

      await _tap(tester, 'Save entry');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DesignSystemInlineCallout>(
              find.byType(DesignSystemInlineCallout),
            )
            .text,
        startsWith(
          'Another version came in while you were deciding, '
          'from: Habitat Console.',
        ),
      );
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(find.textContaining('Edited on 3 devices.'), findsOneWidget);
      verifyNever(() => bench.delegate.beamToReplacementNamed(any()));
    });
  });

  group('a save that is not made', () {
    // The resolution applies only over the version shown
    // (`specs/tla/TaskFieldWrites.tla`, ResolveOnStored).
    testWidgets('because the entry changed meanwhile shows it as it now is, '
        'names the change and keeps the choices', (tester) async {
      final bench = _Bench(stored: _here);
      await bench.show(tester, [conflictOf(_there)]);
      await tester.tap(_swap('Seal hatch two'));
      await tester.pumpAndSettle();
      bench.onWrite = () async {
        bench.stored = _here.copyWith(
          meta: _here.meta.copyWith(
            private: true,
            vectorClock: const VectorClock({'own': 3, 'mac': 1}),
          ),
        );
        return false;
      };

      await tester.tap(find.widgetWithText(DesignSystemButton, 'Save entry'));
      // Frame by frame: the entry stays on screen while it is read again.
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump();
        expect(find.byType(MergedEntryCard), findsOneWidget);
      }
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<DesignSystemInlineCallout>(
              find.byType(DesignSystemInlineCallout),
            )
            .text,
        startsWith('Changed while you were deciding: Private: Yes.'),
      );
      expect(_shown('Seal hatch two'), findsOneWidget);
      expect(find.text('Private'), findsOneWidget);
      verifyNever(() => bench.delegate.beamToReplacementNamed(any()));

      bench.onWrite = null;
      await _tap(tester, 'Save entry');
      expect(bench.written.last.meta.private, isTrue);
      expect(bench.written.last.entryText?.plainText, 'Seal hatch two');
    });

    testWidgets('for no reason the page can show, or with an error, says so '
        'and can be repeated', (tester) async {
      final bench = _Bench(stored: _here)..onWrite = () async => false;
      await bench.show(tester, [conflictOf(_there)]);

      await _tap(tester, 'Save entry');
      expect(_toast(tester).tone, DesignSystemToastTone.error);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      bench.onWrite = () => Future.error(StateError('disk full'));
      await _tap(tester, 'Save entry');
      expect(_toast(tester).description, contains('disk full'));
      verifyNever(() => bench.delegate.beamToReplacementNamed(any()));

      bench.onWrite = null;
      await _tap(tester, 'Save entry');
      expect(bench.beamedTo, conflictsPath);
    });
  });
}
