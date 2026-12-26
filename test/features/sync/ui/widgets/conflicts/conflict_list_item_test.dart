import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/state/synced_audio_inference_providers.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_list_item.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

import '../../../../../test_data/test_data.dart';
import '../../../../../test_utils/screenshot_harness.dart';
import '../../../../../widget_test_utils.dart';
import 'conflict_test_entities.dart';

const _wide = Size(900, 1200);
const _compact = Size(390, 1200);

const _own = VectorClock({'own': 14, 'mac': 13, 'console': 13});
const _mac = VectorClock({'own': 13, 'mac': 14, 'console': 13});
const _console = VectorClock({'own': 13, 'mac': 13, 'console': 14});

SyncNodeProfile _node(String host, String name, String platform) =>
    SyncNodeProfile(
      hostId: host,
      displayName: name,
      platform: platform,
      capabilities: const [],
      updatedAt: DateTime(2024, 3, 15),
    );

ConflictGroup _group(
  JournalEntity stored,
  List<JournalEntity> versions, {
  ConflictStatus status = ConflictStatus.unresolved,
}) => groupConflicts(
  [for (final v in versions) conflictOf(v, status: status)],
  stored: {stored.meta.id: stored},
  ownHost: 'own',
).first;

JournalEntity _at(JournalEntity entity, DateTime updatedAt) =>
    entity.copyWith(meta: entity.meta.copyWith(updatedAt: updatedAt));

Future<void> _pump(
  WidgetTester tester,
  ConflictGroup group, {
  Size surface = _compact,
  VoidCallback? onTap,
  bool showPrivate = false,
  double textScale = 1,
  Locale? locale,
}) async {
  tester.view
    ..physicalSize = surface
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    makeTestableWidget(
      ConflictListItem(group: group, onTap: onTap),
      locale: locale,
      mediaQueryData: MediaQueryData(
        size: surface,
        textScaler: TextScaler.linear(textScale),
      ),
      overrides: [
        categoriesStreamProvider.overrideWith(
          (ref) => Stream.value([categoryMindfulness]),
        ),
        configFlagProvider.overrideWith(
          (ref, flag) => Stream.value(showPrivate),
        ),
        knownSyncNodesProvider.overrideWith(
          (ref) => Stream.value([
            _node('mac', 'Mission Control Mac', 'macos'),
            _node('console', 'Orbital Habitat Console', 'linux'),
          ]),
        ),
      ],
    ),
  );
  await tester.pump();
  await tester.pump();
}

JournalEntity _listOf({
  required VectorClock clock,
  List<String> items = const [],
  List<String> tasks = const [],
}) => Checklist(
  meta: metaOf(vectorClock: clock),
  data: ChecklistData(
    title: 'Packing',
    linkedChecklistItems: items,
    linkedTasks: tasks,
  ),
);

void main() {
  // The layout tests measure text, so they pin its font.
  setUpAll(loadAppFonts);

  setUp(() {
    final isMobile = platform.isMobile;
    platform.isMobile = true;
    addTearDown(() => platform.isMobile = isMobile);
  });

  final onHoldUrgent = taskOf(
    title: 'Inspect the habitat',
    text: 'a',
    status: TaskStatus.onHold(
      id: 'h',
      createdAt: DateTime(2024, 3, 15),
      utcOffset: 0,
      reason: '',
    ),
    priority: TaskPriority.p0Urgent,
    vectorClock: _own,
  );
  final inProgressHigh = taskOf(
    title: 'Launch the habitat',
    text: 'b',
    status: TaskStatus.inProgress(
      id: 'p',
      createdAt: DateTime(2024, 3, 15),
      utcOffset: 0,
    ),
    priority: TaskPriority.p1High,
    vectorClock: _mac,
  );

  group('phone', () {
    testWidgets('names the entry and shows what each device says', (
      tester,
    ) async {
      await _pump(tester, _group(onHoldUrgent, [inProgressHigh]));

      expect(find.text('Inspect the habitat'), findsOneWidget);
      expect(find.text('On Hold, urgent'), findsOneWidget);
      expect(find.text('In progress, high'), findsOneWidget);
      expect(find.text('Title and description differ too'), findsOneWidget);
      // Each value stands on the line of the device that says it.
      expect(
        tester.getTopLeft(find.text('This phone')).dy,
        closeTo(tester.getTopLeft(find.text('On Hold, urgent')).dy, 4),
      );
      expect(
        tester.getTopLeft(find.text('Mission Control Mac')).dy,
        closeTo(tester.getTopLeft(find.text('In progress, high')).dy, 4),
      );
      expect(find.byIcon(LottiIcons.laptop), findsOneWidget);
    });

    testWidgets('three versions are three devices of one row', (tester) async {
      JournalEntity recycler(TaskPriority priority, VectorClock clock) =>
          taskOf(priority: priority, vectorClock: clock);
      await _pump(
        tester,
        _group(recycler(TaskPriority.p0Urgent, _own), [
          recycler(TaskPriority.p1High, _mac),
          recycler(TaskPriority.p3Low, _console),
        ]),
      );

      expect(find.text('Baseline task'), findsOneWidget);
      for (final text in [
        'This phone',
        'Urgent',
        'Mission Control Mac',
        'High',
        'Orbital Habitat Console',
        'Low',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a deletion stands against an edit, in the error colour', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(entryOf(text: 'Futures', vectorClock: _own), [
          entryOf(
            text: 'Futures',
            deletedAt: DateTime(2024, 3, 15, 12),
            vectorClock: _mac,
          ),
        ]),
      );

      expect(find.text('Futures'), findsOneWidget);
      expect(find.text('Edited'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Deleted')).style?.color,
        dsTokensLight.colors.alert.error.ink,
      );
    });

    testWidgets('only the text differs: the passages are shown', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(entryOf(text: 'Cargo\n38 crates', vectorClock: _own), [
          entryOf(text: 'Cargo\n40 crates', vectorClock: _mac),
          entryOf(text: 'Cargo', vectorClock: _console),
        ]),
      );

      expect(find.text('Cargo'), findsOneWidget);
      expect(find.text('38 crates'), findsOneWidget);
      expect(find.text('40 crates'), findsOneWidget);
      expect(find.text('Without this text'), findsOneWidget);
    });

    testWidgets('a value that would not explain itself carries its label', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(
          entryOf(
            categoryId: categoryMindfulness.id,
            starred: true,
            vectorClock: _own,
          ),
          [entryOf(vectorClock: _mac)],
        ),
      );

      expect(
        find.text('${categoryMindfulness.name}, Starred: Yes'),
        findsOneWidget,
      );
      expect(find.text('Category: Not set, Starred: Not set'), findsOneWidget);
    });

    testWidgets('three fields below are joined by commas and one "and"', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(
          taskOf(
            title: 'A',
            text: 'a',
            priority: TaskPriority.p0Urgent,
            due: DateTime(2024, 4),
            estimate: const Duration(hours: 1),
            vectorClock: _own,
          ),
          [taskOf(title: 'B', text: 'b', vectorClock: _mac)],
        ),
      );

      expect(
        find.text('Title, description and estimate differ too'),
        findsOneWidget,
      );
    });

    testWidgets('one field below is singular, and a text is no description', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(entryOf(text: 'a', starred: true, vectorClock: _own), [
          entryOf(text: 'b', vectorClock: _mac),
        ]),
      );

      expect(find.text('Text differs too'), findsOneWidget);
    });

    testWidgets('details no field covers read as edits', (tester) async {
      await _pump(
        tester,
        _group(_listOf(tasks: [], clock: _own), [
          _listOf(tasks: ['t'], clock: _mac),
        ]),
      );

      expect(find.text('Edited'), findsNWidgets(2));
      expect(find.text('Other details differ'), findsOneWidget);
    });

    testWidgets('lists that differ only in their items say all of them stay', (
      tester,
    ) async {
      await _pump(
        tester,
        _group(_listOf(items: ['a'], clock: _own), [
          _listOf(items: ['b'], clock: _mac),
        ]),
      );

      expect(
        find.text('The lists differ. What each of them holds is kept.'),
        findsOneWidget,
      );
      expect(find.text('All versions say the same'), findsNothing);
    });

    testWidgets('values of single types are shown as they read', (
      tester,
    ) async {
      ChecklistItem item({required bool checked, required VectorClock clock}) =>
          ChecklistItem(
            meta: metaOf(vectorClock: clock),
            data: ChecklistItemData(
              title: 'Sardines',
              isChecked: checked,
              linkedChecklists: const [],
            ),
          );
      await _pump(
        tester,
        _group(item(checked: false, clock: _own), [
          item(checked: true, clock: _mac),
        ]),
      );

      expect(find.text('Not done'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('versions that agree say so', (tester) async {
      await _pump(
        tester,
        _group(entryOf(vectorClock: _own), [entryOf(vectorClock: _mac)]),
      );

      expect(find.text('All versions say the same'), findsOneWidget);
    });

    testWidgets('entries of two types are told apart by them', (tester) async {
      final audio = audioOf(duration: const Duration(minutes: 1));
      await _pump(
        tester,
        _group(entryOf(vectorClock: _own), [
          audio.copyWith(
            meta: audio.meta.copyWith(id: 'e1', vectorClock: _mac),
          ),
        ]),
      );

      expect(find.text('Text'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);
    });

    testWidgets('an entry without a name goes by its type and date', (
      tester,
    ) async {
      final audio = audioOf(duration: const Duration(minutes: 1));
      await _pump(tester, _group(audio, [audio]));

      expect(find.textContaining(RegExp('^Audio, .*2024')), findsOneWidget);
    });
  });

  group('private entry', () {
    final group = _group(
      entryOf(text: 'Secret\nmine', vectorClock: _own),
      [entryOf(text: 'Secret\ntheirs', private: true, vectorClock: _mac)],
    );

    testWidgets('shows no name and no values while hidden', (tester) async {
      var taps = 0;
      await _pump(tester, group, onTap: () => taps++);

      expect(find.text('Private entry'), findsOneWidget);
      expect(find.text('This phone'), findsOneWidget);
      expect(find.text('Mission Control Mac'), findsOneWidget);
      for (final secret in ['Secret', 'mine', 'theirs', 'Private: ', 'text']) {
        expect(find.textContaining(secret), findsNothing, reason: secret);
      }

      await tester.tap(find.text('Private entry'));
      expect(taps, 1);
    });

    testWidgets('is shown like any other when private entries are', (
      tester,
    ) async {
      await _pump(tester, group, showPrivate: true);

      expect(find.text('Secret'), findsOneWidget);
      expect(find.text('Private: Yes'), findsOneWidget);
      expect(find.text('Private entry'), findsNothing);
    });

    for (final status in ConflictStatus.values) {
      testWidgets('shows its devices and no time: ${status.name}, desktop', (
        tester,
      ) async {
        await _pump(
          tester,
          _group(
            entryOf(text: 'Secret', private: true, vectorClock: _own),
            [entryOf(text: 'Other', private: true, vectorClock: _mac)],
            status: status,
          ),
          surface: _wide,
        );

        final texts = [
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            text.data,
        ];
        expect(texts, ['Private entry', 'This device', 'Mission Control Mac']);
      });
    }
  });

  testWidgets('a resolved conflict shows its name and when it arose', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2024, 3, 15, 18)), () async {
      await _pump(
        tester,
        _group(
          entryOf(text: 'Fish feeder', vectorClock: _own),
          [entryOf(text: 'Fish feeder', vectorClock: _mac)],
          status: ConflictStatus.resolved,
        ),
        surface: _wide,
      );
    });

    expect(find.text('Fish feeder'), findsOneWidget);
    expect(
      find.textContaining(RegExp('^Conflict from 12:00')),
      findsOneWidget,
    );
    expect(find.text('This phone'), findsNothing);
  });

  group('desktop', () {
    setUp(() {
      final isMacOS = platform.isMacOS;
      platform.isMobile = false;
      platform.isMacOS = false;
      addTearDown(() => platform.isMacOS = isMacOS);
    });

    testWidgets('stands the devices beside the name, each with its time', (
      tester,
    ) async {
      await withClock(Clock.fixed(DateTime(2024, 3, 15, 18)), () async {
        await _pump(
          tester,
          _group(_at(onHoldUrgent, DateTime(2024, 3, 15, 10, 22)), [
            _at(inProgressHigh, DateTime(2024, 3, 14, 9, 5)),
          ]),
          surface: _wide,
        );
      });

      final own = find.textContaining(RegExp('^This computer, 10:22'));
      expect(own, findsOneWidget);
      // Not today: with its date.
      expect(
        find.textContaining(RegExp('^Mission Control Mac, .*2024.* 9:05')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(own).dx,
        greaterThan(tester.getTopRight(find.text('Inspect the habitat')).dx),
      );
    });
  });

  testWidgets('one button that reads the name and every value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _group(onHoldUrgent, [inProgressHigh]),
      onTap: () {},
    );

    final data = tester
        .getSemantics(find.byType(ConflictListItem))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(
      data.label.split('\n'),
      [
        'Inspect the habitat',
        'This phone',
        'On Hold, urgent',
        'Mission Control Mac',
        'In progress, high',
        'Title and description differ too',
      ],
    );
    handle.dispose();
  });

  testWidgets('the chevron shows only on a row that opens', (tester) async {
    final group = _group(onHoldUrgent, [inProgressHigh]);
    await _pump(tester, group);
    expect(find.byIcon(LottiIcons.chevronRight), findsNothing);

    var taps = 0;
    await _pump(tester, group, onTap: () => taps++);
    expect(find.byIcon(LottiIcons.chevronRight), findsOneWidget);
    await tester.tap(find.byType(ConflictListItem));
    expect(taps, 1);
  });

  testWidgets('lifts off the list on a level02 card with a hairline', (
    tester,
  ) async {
    await _pump(tester, _group(onHoldUrgent, [inProgressHigh]));

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(ConflictListItem),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, dsTokensLight.colors.background.level02);
    expect(
      (material.shape! as RoundedRectangleBorder).side.color,
      dsTokensLight.colors.decorative.level01,
    );
  });

  testWidgets('large text stands a device over what it says', (tester) async {
    await _pump(
      tester,
      _group(onHoldUrgent, [inProgressHigh]),
      surface: const Size(320, 1200),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('On Hold, urgent')).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('This phone')).dy,
      ),
    );
  });

  for (final surface in [const Size(320, 1200), _wide]) {
    testWidgets(
      'long German names and labels fit on ${surface.width.round()} px',
      (tester) async {
        const name =
            'Donaudampfschifffahrtsgesellschaftskapitänsmützenabzeichen '
            'für die Orbitalstation nachbestellen';
        final mine = taskOf(
          title: name,
          estimate: const Duration(hours: 3),
          due: DateTime(2024, 4),
          text: 'a',
          vectorClock: _own,
        );
        final theirs = taskOf(title: 'B', text: 'b', vectorClock: _mac);
        await _pump(
          tester,
          _group(mine, [theirs]),
          surface: surface,
          locale: const Locale('de'),
          onTap: () {},
        );

        expect(tester.takeException(), isNull);
        expect(find.text(name), findsOneWidget);
        expect(
          find.text('Titel und Beschreibung weichen auch ab'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('a text without any words is still an entry', (tester) async {
    await _pump(
      tester,
      _group(
        JournalEntry(
          meta: metaOf(vectorClock: _own),
          entryText: const EntryText(plainText: '   '),
        ),
        [entryOf(text: '', vectorClock: _mac)],
      ),
    );

    expect(find.textContaining(RegExp('^Text, ')), findsOneWidget);
  });
}
