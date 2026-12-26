import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/labels/ui/widgets/label_chip.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_detail_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_passage.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_text_editing.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/merged_entry_card.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/seen_region.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';
import 'conflict_test_entities.dart';

const _sources = <ConflictSource>[
  (
    device: (
      icon: LottiIcons.phone,
      name: 'This phone',
      kind: ConflictDeviceKind.thisPhone,
    ),
    kind: ConflictDeviceKind.thisPhone,
    name: 'This phone',
    time: '10:05',
  ),
  (
    device: (
      icon: LottiIcons.laptop,
      name: 'The Mac',
      kind: ConflictDeviceKind.named,
    ),
    kind: ConflictDeviceKind.named,
    name: 'The Mac',
    time: '10:00',
  ),
  (
    device: (
      icon: LottiIcons.laptop,
      name: 'The console',
      kind: ConflictDeviceKind.named,
    ),
    kind: ConflictDeviceKind.named,
    name: 'The console',
    time: '09:55',
  ),
];

LabelDefinition _label(String id, String name) => LabelDefinition(
  id: id,
  name: name,
  color: '#ff0000',
  createdAt: DateTime(2024, 3, 15),
  updatedAt: DateTime(2024, 3, 15),
  vectorClock: null,
);

void main() {
  late List<(EntryField, int)> picks;
  late List<(int, int)> passagePicks;

  setUp(() {
    picks = [];
    passagePicks = [];
  });

  /// Shows [local], the version started from, against [remote] and [third].
  Future<void> pump(
    WidgetTester tester,
    JournalEntity local,
    JournalEntity remote, {
    JournalEntity? third,
    bool isWide = false,
    bool isReadOnly = false,
    double textScale = 1,
    Locale locale = const Locale('en'),
    ConflictDecision Function(ConflictDecision)? decide,
    ConflictTextActions? textActions,
  }) async {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => cache.getLabelById(any())).thenReturn(null);
    when(() => cache.getDataTypeById(any())).thenReturn(null);
    final size = Size(isWide ? 1000 : 390, 1200);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) => Localizations.override(
                context: context,
                locale: locale,
                child: MergedEntryCard(
                  decision: (decide ?? (d) => d)(
                    ConflictDecision.of(
                      ConflictVersions(
                        stored: local,
                        open: [remote, ?third],
                      ),
                    ).startFrom(0),
                  ),
                  textActions: textActions,
                  sources: _sources,
                  isWide: isWide,
                  regions: SeenRegions(),
                  onPick: isReadOnly
                      ? null
                      : (field, side) => picks.add((field, side)),
                  onPickPassage: isReadOnly
                      ? null
                      : (slot, side) => passagePicks.add((slot, side)),
                  onSeen: (_) {},
                  onSeePassage: (_) {},
                ),
              ),
            ),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        overrides: [
          entitiesCacheServiceProvider.overrideWithValue(cache),
          categoriesStreamProvider.overrideWith(
            (ref) => Stream.value([categoryMindfulness]),
          ),
          labelsStreamProvider.overrideWith(
            (ref) => Stream.value([
              _label('hull', 'Hull'),
              _label('parts', 'Spare parts'),
            ]),
          ),
        ],
      ),
    );
    if (textActions?.editor == null) {
      await tester.pumpAndSettle();
    } else {
      // The caret blinks for ever.
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ConflictTextActions actions({
    ConflictTextEditor? editor,
    void Function({required bool useAll})? onUseAll,
  }) {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    return ConflictTextActions(
      editor: editor,
      scrollController: scroll,
      onUseAll: onUseAll ?? ({required useAll}) {},
      onEdit: () {},
      onDone: () {},
    );
  }

  JournalEntity remote(JournalEntity entity) => entity.copyWith(
    meta: entity.meta.copyWith(vectorClock: const VectorClock({'b': 1})),
  );

  DsPill pill(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(DsPill, label));

  testWidgets('a value both share is stated, one neither has is not', (
    tester,
  ) async {
    await pump(
      tester,
      taskOf(title: 'Mine', estimate: const Duration(hours: 2)),
      remote(taskOf(title: 'Theirs', estimate: const Duration(hours: 2))),
    );

    // The fixture's task is starred.
    for (final label in ['Open', 'Medium', '2h', 'Starred']) {
      expect(pill(tester, label).variant, isNot(DsPillVariant.muted));
    }
    expect(find.text('No due date'), findsNothing);
    expect(find.text('Not private'), findsNothing);
    expect(find.byType(ConflictSwapPill), findsNothing);
  });

  testWidgets('a value only the other version has stands as missing, with '
      'the value beside it', (tester) async {
    await pump(
      tester,
      taskOf(),
      remote(taskOf(estimate: const Duration(hours: 2))),
    );

    expect(pill(tester, 'No estimate').variant, DsPillVariant.muted);
    final swap = find.widgetWithText(ConflictSwapPill, '2h');
    // In line with the value it would replace, its device next to it.
    expect(
      tester.getCenter(swap).dy,
      closeTo(tester.getCenter(find.text('No estimate')).dy, 1),
    );
    expect(find.text('The Mac'), findsOneWidget);

    await tester.tap(swap);
    expect(picks, [(EntryField.estimate, 1)]);
  });

  testWidgets('above the usual text size each value has a line of its own', (
    tester,
  ) async {
    await pump(
      tester,
      taskOf(),
      remote(taskOf(priority: TaskPriority.p1High)),
      textScale: 1.4,
    );
    expect(
      tester.getRect(find.byType(ConflictSwapPill)).top,
      greaterThanOrEqualTo(
        tester.getRect(find.widgetWithText(DsPill, 'Medium')).bottom,
      ),
    );
    expect(
      tester.getRect(find.widgetWithText(DsPill, 'Medium')).top,
      greaterThanOrEqualTo(
        tester.getRect(find.widgetWithText(DsPill, 'Open')).bottom,
      ),
    );
  });

  testWidgets('a status with a reason is told in full, below the status', (
    tester,
  ) async {
    TaskStatus blocked(String reason) => TaskStatus.blocked(
      id: 's',
      createdAt: DateTime(2024, 3, 15),
      utcOffset: 0,
      reason: reason,
    );
    await pump(
      tester,
      taskOf(status: blocked('No sealant left in the store')),
      remote(taskOf(status: blocked('Waiting for the airlock crew'))),
    );

    expect(find.text('No sealant left in the store'), findsOneWidget);
    expect(find.byType(ConflictSwapPill), findsNothing);
    final block = find.byType(ConflictSwapBlock);
    expect(
      find.descendant(
        of: block,
        matching: find.text(
          'Blocked: Waiting for the airlock crew',
          findRichText: true,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(block);
    expect(picks, [(EntryField.status, 1)]);
  });

  group('three versions', () {
    JournalEntity third(JournalEntity entity) => entity.copyWith(
      meta: entity.meta.copyWith(vectorClock: const VectorClock({'c': 1})),
    );
    TaskStatus blocked() => TaskStatus.blocked(
      id: 's',
      createdAt: DateTime(2024, 3, 15),
      utcOffset: 0,
      reason: '',
    );
    TaskStatus groomed() => TaskStatus.groomed(
      id: 's',
      createdAt: DateTime(2024, 3, 15),
      utcOffset: 0,
    );

    testWidgets('that differ offer one value each, one below the other with '
        'its device', (tester) async {
      await pump(
        tester,
        taskOf(),
        remote(taskOf(status: groomed())),
        third: third(taskOf(status: blocked())),
      );

      final first = find.widgetWithText(ConflictSwapPill, 'Groomed');
      final second = find.widgetWithText(ConflictSwapPill, 'Blocked');
      expect(
        tester.getRect(second).top,
        greaterThanOrEqualTo(tester.getRect(first).bottom),
      );
      for (final (value, device) in [
        (first, 'The Mac'),
        (second, 'The console'),
      ]) {
        expect(
          tester.getCenter(find.text(device)).dy,
          closeTo(tester.getCenter(value).dy, 1),
          reason: device,
        );
      }

      await tester.tap(second);
      await tester.tap(first);
      expect(picks, [(EntryField.status, 2), (EntryField.status, 1)]);
    });

    testWidgets(
      'of which two agree offer their value once, with both devices',
      (tester) async {
        await pump(
          tester,
          taskOf(),
          remote(taskOf(status: blocked())),
          third: third(taskOf(status: blocked())),
        );
        expect(
          find.widgetWithText(ConflictSwapPill, 'Blocked'),
          findsOneWidget,
        );
        expect(find.text('The Mac, The console'), findsOneWidget);
      },
    );

    testWidgets('stand beside the card where there is room, each on its own', (
      tester,
    ) async {
      await pump(
        tester,
        entryOf(text: 'Seal hatch one'),
        remote(entryOf(text: 'Seal hatch two')),
        third: third(entryOf(text: 'Seal hatch three')),
        isWide: true,
      );
      final blocks = find.byType(ConflictSwapBlock);
      expect(blocks, findsNWidgets(2));
      expect(
        tester.getRect(blocks.at(1)).top,
        greaterThanOrEqualTo(tester.getRect(blocks.at(0)).bottom),
      );
      await tester.tap(blocks.at(1));
      expect(picks, [(EntryField.body, 2)]);
    });

    testWidgets('of a text can all be used, and then one again', (
      tester,
    ) async {
      final calls = <bool>[];
      Future<void> show(ConflictDecision Function(ConflictDecision)? decide) =>
          pump(
            tester,
            entryOf(text: 'Seal hatch one'),
            remote(entryOf(text: 'Seal hatch two')),
            third: third(entryOf(text: 'Seal hatch three')),
            decide: decide,
            textActions: actions(
              onUseAll: ({required useAll}) => calls.add(useAll),
            ),
          );

      await show(null);
      await tester.tap(find.text('Use all texts'));
      await show((decision) => decision.useAllTexts(useAll: true));
      expect(find.byType(ConflictSwapBlock), findsNothing);
      await tester.tap(find.text('Use one text'));
      expect(calls, [true, false]);
    });
  });

  testWidgets('labels are told apart by name', (tester) async {
    await pump(
      tester,
      entryOf(labelIds: ['hull', 'gone']),
      remote(entryOf(labelIds: ['hull', 'parts'])),
    );

    expect(find.widgetWithText(LabelChip, 'Hull'), findsOneWidget);
    expect(
      pill(tester, 'Unavailable label').variant,
      DsPillVariant.muted,
    );
    expect(
      tester.widget<ConflictOtherText>(find.byType(ConflictOtherText)).runs,
      [('Hull', false), (', ', false), ('Spare parts', true)],
    );
    await tester.tap(find.byType(ConflictSwapBlock));
    expect(picks, [(EntryField.labels, 1)]);
  });

  testWidgets('no labels against some is said on the card', (tester) async {
    await pump(tester, entryOf(), remote(entryOf(labelIds: ['hull'])));
    expect(pill(tester, 'No labels').variant, DsPillVariant.muted);
    expect(find.text('Hull', findRichText: true), findsOneWidget);
  });

  testWidgets('the category goes by its name and colour, the missing one by '
      'words', (tester) async {
    await pump(
      tester,
      entryOf(categoryId: categoryMindfulness.id),
      remote(entryOf()),
    );
    expect(find.text(categoryMindfulness.name), findsOneWidget);
    expect(
      find.widgetWithText(ConflictSwapPill, 'No category'),
      findsOneWidget,
    );
  });

  testWidgets('the same words formatted otherwise are drawn as they are, and '
      'said to differ', (tester) async {
    await pump(
      tester,
      entryOf().copyWith(entryText: const EntryText(plainText: 'Seal it')),
      remote(
        entryOf().copyWith(
          entryText: const EntryText(
            plainText: 'Seal it',
            quill: r'[{"insert":"Seal","attributes":{"bold":true}},{"insert":" it\n"}]',
          ),
        ),
      ),
    );

    expect(find.text('Formatting differs'), findsOneWidget);
    expect(find.byType(ConflictOtherText), findsNothing);
    // The words are drawn twice, and a tap on them takes the version.
    expect(
      find.textContaining('Seal it', findRichText: true),
      findsNWidgets(2),
    );
    await tester.tapAt(tester.getCenter(find.byType(ConflictSwapBlock)));
    expect(picks, [(EntryField.body, 1)]);
  });

  testWidgets('a text on one side only is missing on the other', (
    tester,
  ) async {
    await pump(tester, entryOf(text: ''), remote(entryOf(text: 'Seal it')));
    expect(find.text('Without this text'), findsOneWidget);
    expect(find.text('Seal it', findRichText: true), findsOneWidget);

    await pump(tester, entryOf(text: 'Seal it'), remote(entryOf(text: '')));
    expect(find.text('Without this text', findRichText: true), findsOneWidget);
  });

  group('the text of the user', () {
    final mine = entryOf(text: 'Hatch one');
    final theirs = remote(entryOf(text: 'Hatch two'));
    ConflictDecision edited(ConflictDecision d) =>
        d.edit(const EntryText(plainText: 'Hatch three'));

    for (final isWide in [false, true]) {
      testWidgets('is marked as edited, and either version can replace it, '
          '${isWide ? 'beside' : 'below'} it', (tester) async {
        await pump(
          tester,
          mine,
          theirs,
          isWide: isWide,
          decide: edited,
          textActions: actions(),
        );

        expect(find.text('Edited by you'), findsOneWidget);
        expect(find.text('Use both texts'), findsNothing);
        final blocks = find.byType(ConflictSwapBlock);
        expect(blocks, findsNWidgets(2));
        final text = tester.getRect(find.text('Edited by you'));
        final block = tester.getRect(blocks.first);
        final button = tester.getRect(find.text('Edit text'));
        // The label lines up with the text above it.
        expect(button.left, moreOrLessEquals(text.left, epsilon: 1));
        if (isWide) {
          expect(block.left, greaterThan(text.right));
        } else {
          expect(block.top, greaterThan(text.bottom));
          expect(button.top, greaterThan(tester.getRect(blocks.last).bottom));
        }

        await tester.tap(blocks.first);
        await tester.tap(blocks.last);
        expect(picks, [
          (EntryField.body, 0),
          (EntryField.body, 1),
        ]);
      });
    }

    testWidgets('stands against one version once both say the same', (
      tester,
    ) async {
      await pump(
        tester,
        mine,
        remote(entryOf(text: 'Hatch one', starred: true)),
        decide: edited,
        textActions: actions(),
      );
      final block = find.byType(ConflictSwapBlock);
      expect(block, findsOneWidget);
      await tester.tap(block);
      expect(picks.single.$1, EntryField.body);
    });

    testWidgets('while written has a version without text nowhere to add', (
      tester,
    ) async {
      for (final text in [null, const EntryText(plainText: '\n')]) {
        final editor = ConflictTextEditor(
          text: mine.entryText!,
          onChanged: (_) {},
        );
        await pump(
          tester,
          mine,
          remote(entryOf()).copyWith(entryText: text),
          textActions: actions(editor: editor),
        );
        expect(find.byType(ConflictTextField), findsOneWidget);
        expect(find.byType(ConflictSwapBlock), findsNothing);
        await tester.pumpWidget(const SizedBox());
        editor.dispose();
      }
    });

    testWidgets('while written is named to a screen reader, as is adding the '
        'other version', (tester) async {
      final editor = ConflictTextEditor(
        text: mine.entryText!,
        onChanged: (_) {},
      );
      addTearDown(editor.dispose);
      await pump(tester, mine, theirs, textActions: actions(editor: editor));

      expect(
        tester.widget<ConflictTextField>(find.byType(ConflictTextField)).label,
        'Text',
      );
      expect(
        find.bySemanticsLabel('Add to your text, The Mac: Hatch two'),
        findsOneWidget,
      );
    });

    testWidgets('cannot be both where a version has none', (tester) async {
      await pump(
        tester,
        mine,
        remote(entryOf(text: '')),
        textActions: actions(),
      );
      expect(find.text('Use both texts'), findsNothing);
      expect(find.text('Edit text'), findsOneWidget);
    });

    testWidgets('has no buttons on a page for reading only', (tester) async {
      await pump(tester, mine, theirs);
      expect(find.text('Edit text'), findsNothing);
      expect(find.byType(ConflictSwapBlock), findsOneWidget);
    });
  });

  testWidgets('an entry with neither name nor text goes by what it is', (
    tester,
  ) async {
    final (entity, _) = entriesOfEveryType['Health']!;
    await pump(
      tester,
      entity,
      remote(entity.copyWith(meta: entity.meta.copyWith(starred: true))),
    );
    expect(find.text('Health'), findsOneWidget);
  });

  testWidgets("an audio's length follows the version: nothing to tap", (
    tester,
  ) async {
    await pump(
      tester,
      audioOf(duration: const Duration(seconds: 60)),
      remote(audioOf(duration: const Duration(seconds: 90))),
    );
    expect(find.text('1:00'), findsOneWidget);
    final swap = tester.widget<ConflictSwapPill>(
      find.byType(ConflictSwapPill),
    );
    expect(swap.label, '1:30');
    expect(swap.onTap, isNull);
    expect(swap.semanticsLabel, isNot(startsWith('Use')));
  });

  testWidgets('wide, the short values share one line, their other values two '
      'to a line beside it', (tester) async {
    await pump(
      tester,
      taskOf(),
      remote(
        taskOf(
          priority: TaskPriority.p1High,
          estimate: const Duration(hours: 2),
        ),
      ),
      isWide: true,
    );

    final values = [
      for (final label in ['Open', 'Medium', 'No estimate'])
        tester.getRect(find.widgetWithText(DsPill, label)),
    ];
    expect({for (final rect in values) rect.top}, hasLength(1));
    final blocks = [
      for (final i in [0, 1])
        tester.getRect(find.byType(ConflictSwapBlock).at(i)),
    ];
    expect(blocks[0].top, blocks[1].top);
    expect(blocks[1].right - blocks[0].left, 304);
    expect(blocks[0].left, greaterThan(values.last.right));
  });

  testWidgets('wide, a value with a word too long for half the column gives '
      'every other value a line of its own', (tester) async {
    await pump(
      tester,
      taskOf(due: DateTime(2024, 3, 20)),
      remote(taskOf(priority: TaskPriority.p1High)),
      isWide: true,
      // "Kein Fälligkeitsdatum" does not fit, in the app's font either.
      locale: const Locale('de'),
    );

    final blocks = [
      for (final i in [0, 1])
        tester.getRect(find.byType(ConflictSwapBlock).at(i)),
    ];
    expect(blocks[1].top, greaterThan(blocks[0].bottom));
    expect({for (final rect in blocks) rect.width}, {304});
  });

  group('a long text', () {
    JournalEntity note(List<String> passages) =>
        entryOf(text: passages.join('\n\n'));
    final mine = note(['Ring', 'Weigh the squid today', 'Ice melts', 'End']);
    final theirs = remote(
      note(['Ring', 'Weigh the squid now', 'Krill called', 'End']),
    );

    Finder shown(String text) => find.byWidgetPredicate(
      (widget) =>
          widget is ConflictFormattedText &&
          widget.text?.plainText.trim() == text,
    );
    final swap = find.byWidgetPredicate(
      (widget) => widget is ConflictSwapBlock && !widget.isAbsent,
    );
    final frame = find.byWidgetPredicate(
      (widget) => widget is ConflictSwapBlock && widget.isAbsent,
    );

    testWidgets('has the other wording directly below a changed passage, a '
        'frame where a passage is missing, and lets its own be left out', (
      tester,
    ) async {
      await pump(tester, mine, theirs, textActions: actions());

      double top(Finder finder) => tester.getRect(finder).top;
      final order = [
        shown('Ring'),
        shown('Weigh the squid today'),
        swap,
        shown('Ice melts'),
        find.text('Leave out'),
        frame,
        shown('End'),
        find.text('Edit text'),
      ];
      for (var i = 1; i < order.length; i++) {
        expect(top(order[i]), greaterThan(top(order[i - 1])));
      }
      expect(find.text('Only on this phone'), findsOneWidget);
      expect(
        find.descendant(of: frame, matching: find.text('Only on The Mac')),
        findsOneWidget,
      );
      // Both texts would repeat what they share.
      expect(find.text('Use both texts'), findsNothing);

      await tester.tap(swap);
      await tester.tap(find.text('Leave out'));
      await tester.tap(frame);
      expect(passagePicks, [(1, 1), (2, 1), (3, 1)]);
      expect(picks, isEmpty);
    });

    testWidgets('marks only the words that are not shared, and says to a '
        'screen reader what a tap does', (tester) async {
      await pump(tester, mine, theirs);

      expect(
        tester
            .widget<ConflictOtherText>(
              find.descendant(
                of: swap,
                matching: find.byType(ConflictOtherText),
              ),
            )
            .runs,
        [('Weigh the squid ', false), ('now', true)],
      );
      expect(
        [
          tester.widget<ConflictSwapBlock>(swap).semanticsLabel,
          tester.widget<ConflictSwapBlock>(frame).semanticsLabel,
          tester
              .widget<ConflictSwapPill>(find.byType(ConflictSwapPill))
              .semanticsLabel,
        ],
        [
          'Use this passage Weigh the squid now from The Mac',
          'Add: Krill called, Only on The Mac',
          'Leave out: Ice melts, Only on this phone',
        ],
      );
    });

    testWidgets('wide, has a frame in the text and what replaces a passage '
        'beside it', (tester) async {
      await pump(tester, mine, theirs, isWide: true);

      final text = tester.getRect(shown('Weigh the squid today'));
      expect(tester.getRect(swap).left, greaterThan(text.right));
      expect(tester.getRect(swap).width, 304);
      expect(tester.getRect(frame).left, text.left);
      expect(
        tester.getRect(find.text('Leave out')).left,
        greaterThan(text.right),
      );
    });

    testWidgets('draws a passage that only looks different', (tester) async {
      EntryText text(Map<String, dynamic> format) => EntryText(
        plainText: 'Ring\nSquid keeps\n',
        quill: jsonEncode([
          {'insert': 'Ring\nSquid '},
          {'insert': 'keeps', if (format.isNotEmpty) 'attributes': format},
          {'insert': '\n'},
        ]),
      );
      await pump(
        tester,
        mine.copyWith(entryText: text({})),
        theirs.copyWith(entryText: text({'bold': true})),
      );

      expect(
        find.descendant(
          of: swap,
          matching: find.byType(ConflictFormattedText),
        ),
        findsOneWidget,
      );
      expect(find.text('Formatting differs'), findsOneWidget);
    });

    testWidgets('says of a passage in another place that it is, not that '
        'other devices lack it', (tester) async {
      await pump(
        tester,
        note(['Ring', 'Squid keeps', 'Krill called', 'End']),
        remote(note(['Ring', 'Krill called', 'Squid keeps', 'End'])),
      );

      expect(find.text('In this place on this phone'), findsOneWidget);
      expect(find.text('In this place on The Mac'), findsOneWidget);
      expect(find.textContaining('Only on'), findsNothing);
    });

    testWidgets('has nothing to decide while it is open whether the entry is '
        'kept', (tester) async {
      final deleted = theirs.copyWith(
        meta: theirs.meta.copyWith(deletedAt: DateTime(2024, 3, 16)),
      );
      await pump(
        tester,
        mine,
        theirs,
        third: deleted,
        textActions: actions(),
      );

      expect(shown(mine.entryText!.plainText), findsOneWidget);
      expect(find.byType(ConflictSwapBlock), findsNothing);
      expect(find.text('Leave out'), findsNothing);
      expect(find.text('Edit text'), findsNothing);

      await pump(
        tester,
        mine,
        theirs,
        third: deleted,
        textActions: actions(),
        decide: (decision) => decision.keepEntry(),
      );
      expect(find.text('Edit text'), findsOneWidget);
      expect(find.byType(ConflictSwapBlock), findsWidgets);
    });

    testWidgets('that two devices add in other words is one passage to add, '
        'and then to swap', (tester) async {
      final short = note(['Ring', 'End']);
      final two = remote(note(['Ring', 'Weigh the squid now', 'End']));
      final three = remote(note(['Ring', 'Weigh the squid soon', 'End']));
      await pump(tester, short, two, third: three);
      expect(frame, findsNWidgets(2));

      await pump(
        tester,
        short,
        two,
        third: three,
        decide: (decision) => decision.pickPassage(1, 1),
      );
      expect(frame, findsNothing);
      expect(
        find.descendant(of: swap, matching: find.text('The console, 09:55')),
        findsOneWidget,
      );
      expect(find.text('Leave out'), findsOneWidget);
    });

    testWidgets('marks no words in passages too long to compare', (
      tester,
    ) async {
      final long = List.filled(1100, 'squid').join(' ');
      await pump(
        tester,
        note(['Ring', '$long today', 'End']),
        remote(note(['Ring', '$long now', 'End'])),
      );

      expect(
        tester
            .widget<ConflictOtherText>(
              find.descendant(
                of: swap,
                matching: find.byType(ConflictOtherText),
              ),
            )
            .runs,
        [('$long now', false)],
      );
    });

    testWidgets('names a device with the right preposition in Portuguese', (
      tester,
    ) async {
      await pump(tester, mine, theirs, locale: const Locale('pt'));

      expect(find.text('Só neste telefone'), findsOneWidget);
      expect(find.text('Só em The Mac'), findsOneWidget);
    });

    testWidgets('names every device that says the same', (tester) async {
      await pump(tester, mine, theirs, third: theirs);

      expect(find.text('Only on The Mac, The console'), findsOneWidget);
      expect(
        find.descendant(of: swap, matching: find.text('The Mac, The console')),
        findsOneWidget,
      );
    });

    testWidgets('is there to read without anything to tap', (tester) async {
      await pump(tester, mine, theirs, isReadOnly: true);

      expect(find.text('Leave out'), findsNothing);
      expect(find.text('Only on this phone'), findsOneWidget);
      for (final finder in [swap, frame]) {
        final block = tester.widget<ConflictSwapBlock>(finder);
        expect(block.onTap, isNull);
        expect(block.semanticsLabel, isNot(startsWith('Use')));
        expect(block.semanticsLabel, isNot(startsWith('Add')));
      }
    });
  });

  group('values of single types', () {
    JournalEvent event({
      double stars = 0,
      String? cover,
      double cropX = 0.5,
      EventStatus status = EventStatus.planned,
      EventNovelty? novelty,
    }) => JournalEvent(
      meta: metaOf(),
      data: EventData(
        title: 'Launch',
        stars: stars,
        status: status,
        coverArtId: cover,
        coverArtCropX: cropX,
        novelty: novelty,
      ),
    );

    testWidgets('stand on the card, and one tap takes the other', (
      tester,
    ) async {
      await pump(
        tester,
        event(stars: 4),
        event(stars: 5, status: EventStatus.completed),
      );

      expect(find.text('Planned'), findsOneWidget);
      expect(find.text('4 of 5 stars'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      await tester.tap(find.text('5 of 5 stars'));
      expect(picks, [(EntryField.stars, 1)]);
    });

    testWidgets('that agree are shown where they say what the entry is, and '
        'left out where they are an aside', (tester) async {
      await pump(
        tester,
        event(stars: 4, novelty: EventNovelty.firstTime),
        event(
          stars: 4,
          novelty: EventNovelty.firstTime,
          status: EventStatus.completed,
        ),
      );

      expect(find.text('4 of 5 stars'), findsOneWidget);
      expect(find.textContaining('First time'), findsNothing);
    });

    testWidgets('a picture is shown as one, with what the other version has', (
      tester,
    ) async {
      await pump(tester, event(cover: 'one'), event());

      expect(find.text('Cover image'), findsOneWidget);
      expect(
        tester
            .widget<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
            .imageId,
        'one',
      );
      await tester.tap(find.text('Not set'));
      expect(picks, [(EntryField.coverImage, 1)]);
    });

    testWidgets('one picture cut in two ways is drawn both ways', (
      tester,
    ) async {
      await pump(
        tester,
        event(cover: 'one', cropX: 0.2),
        event(cover: 'one', cropX: 0.8),
      );

      expect(
        tester
            .widgetList<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
            .map((picture) => picture.cropX),
        [0.2, 0.8],
      );
    });

    testWidgets('a photo framed in two ways is offered in both', (
      tester,
    ) async {
      RelationshipEntry person(double y) => testRelationship.copyWith(
        data: testRelationship.data.copyWith(
          avatarImageId: 'one',
          avatarCrop: AvatarCrop(y: y),
        ),
      );
      final (above, below) = (person(0.1), person(0.9));
      await pump(tester, above, below);

      expect(
        tester
            .widgetList<ConflictPicture>(find.byType(ConflictPicture))
            .map((picture) => picture.raw),
        [
          entryFieldValue(EntryField.avatar, above),
          entryFieldValue(EntryField.avatar, below),
        ],
      );
      await tester.tap(find.byType(ConflictPicture).last);
      expect(picks, [(EntryField.avatar, 1)]);
    });

    testWidgets('a long one stands under its name on lines of its own', (
      tester,
    ) async {
      CheckInEntry checkIn(String? topic) => CheckInEntry(
        meta: metaOf(),
        data: CheckInData(
          relationshipId: 'r',
          interactionType: CheckInInteractionType.call,
          topics: [?topic],
        ),
      );
      await pump(tester, checkIn('The ice bridge'), checkIn(null));

      expect(find.text('Topics'), findsOneWidget);
      expect(find.text('The ice bridge'), findsOneWidget);
      await tester.tap(find.text('Not set'));
      expect(picks, [(EntryField.topics, 1)]);

      await pump(tester, checkIn(null), checkIn('The ice bridge'));
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('The ice bridge'), findsOneWidget);
    });

    testWidgets('a goal shows both names and definitions, but its coach '
        'decides on them', (tester) async {
      final goal = entriesOfEveryType['Goal']!.$1 as GoalEntry;
      final other = goal.copyWith(
        data: goal.data.copyWith(title: 'Swim', statement: 'Swim daily'),
      );
      await pump(tester, goal, other);

      expect(find.textContaining('Five hauls a week'), findsOneWidget);
      await tester.tap(find.text('Swim'));
      await tester.tap(find.textContaining('Swim daily'));
      expect(picks, isEmpty);
    });

    testWidgets('two that read the same say that more differs', (tester) async {
      MeasurementEntry measured(int hour) => MeasurementEntry(
        meta: metaOf(),
        data: MeasurementData(
          dateFrom: DateTime(2024, 3, 15, hour),
          dateTo: DateTime(2024, 3, 15, hour),
          value: 3,
          dataTypeId: 'gone',
        ),
      );
      await pump(tester, measured(9), measured(10));

      expect(find.textContaining('Measurable not found: 3'), findsNWidgets(2));
      expect(find.textContaining('Other details differ'), findsOneWidget);
      expect(
        tester
            .widget<ConflictSwapPill>(find.byType(ConflictSwapPill))
            .semanticsLabel,
        endsWith('Other details differ'),
      );
    });

    testWidgets('transcripts that read the same say that more differs', (
      tester,
    ) async {
      final audio = entriesOfEveryType['Audio']!.$1 as JournalAudio;
      final at = DateTime(2024, 3, 15, 9);
      JournalAudio of(Map<String, AudioTranscriptTiming> timings) =>
          audio.copyWith(
            data: audio.data.copyWith(
              transcripts: [
                AudioTranscript(
                  created: at,
                  library: 'l',
                  model: 'voxtral',
                  detectedLanguage: 'en',
                  transcript: 'The ice held.',
                ),
              ],
              transcriptTimings: timings,
            ),
          );
      await pump(
        tester,
        of(const {}),
        of({
          at.toIso8601String(): AudioTranscriptTiming(
            createdAt: at,
            audioSha256: 'a',
            sourceFingerprint: 'f',
            sourceVersion: 'v',
            providerId: 'p',
            model: 'm',
            segments: const [],
          ),
        }),
      );

      expect(find.textContaining('The ice held.'), findsNWidgets(2));
      expect(find.textContaining('Other details differ'), findsOneWidget);
      await tester.tap(find.textContaining('The ice held.').last);
      expect(picks, [(EntryField.transcripts, 1)]);
    });

    testWidgets('the reason a project waits is not cut short', (tester) async {
      ProjectEntry project(ProjectStatus status) => ProjectEntry(
        meta: metaOf(),
        data: ProjectData(
          title: 'Habitat',
          status: status,
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
        ),
      );
      final at = DateTime(2024, 3, 15);
      await pump(
        tester,
        project(
          ProjectStatus.onHold(
            id: 'a',
            createdAt: at,
            utcOffset: 0,
            reason: 'The ice is too thin',
          ),
        ),
        project(ProjectStatus.active(id: 'b', createdAt: at, utcOffset: 0)),
      );

      expect(find.text('On Hold'), findsOneWidget);
      expect(find.text('The ice is too thin'), findsOneWidget);
      await tester.tap(find.text('Active'));
      expect(picks, [(EntryField.projectStatus, 1)]);
    });
  });
}
