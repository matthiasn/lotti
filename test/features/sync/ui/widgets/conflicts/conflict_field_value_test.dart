import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

LabelDefinition _label(String id, String name) => LabelDefinition(
  id: id,
  name: name,
  color: '#ff0000',
  createdAt: DateTime(2024, 3, 15),
  updatedAt: DateTime(2024, 3, 15),
  vectorClock: null,
);

void main() {
  late StreamController<List<CategoryDefinition>> categories;

  setUp(() {
    categories = StreamController<List<CategoryDefinition>>.broadcast();
    addTearDown(categories.close);
  });

  Future<void> pump(
    WidgetTester tester,
    EntryField field,
    String? raw, {
    Stream<List<LabelDefinition>> labels = const Stream.empty(),
    String Function(BuildContext, WidgetRef, EntryField, String?) show =
        conflictFieldValue,
  }) {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(
      () => cache.getCategoryById(categoryMindfulness.id),
    ).thenReturn(categoryMindfulness);
    when(() => cache.getLabelById(any())).thenReturn(null);
    when(() => cache.getLabelById('hull')).thenReturn(_label('hull', 'Hull'));
    return tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) => Text(show(context, ref, field, raw)),
        ),
        overrides: [
          entitiesCacheServiceProvider.overrideWithValue(cache),
          categoriesStreamProvider.overrideWith((ref) => categories.stream),
          labelsStreamProvider.overrideWith((ref) => labels),
        ],
      ),
    );
  }

  testWidgets('a category follows its name while it shows', (tester) async {
    await pump(tester, EntryField.category, categoryMindfulness.id);
    // Known from the first frame on, before the definitions are read.
    expect(find.text(categoryMindfulness.name), findsOneWidget);

    categories.add([categoryMindfulness.copyWith(name: 'Renamed')]);
    await tester.pump();
    await tester.pump();
    expect(find.text('Renamed'), findsOneWidget);

    // Deleted, or private and hidden: either way it is not in the stream.
    categories.add([]);
    await tester.pump();
    await tester.pump();
    expect(find.text('Unavailable category'), findsOneWidget);
  });

  testWidgets('a category nothing knows never shows its id', (tester) async {
    await pump(tester, EntryField.category, 'gone');
    expect(find.text('Unavailable category'), findsOneWidget);
  });

  testWidgets('no category reads as not set', (tester) async {
    await pump(tester, EntryField.category, null);
    expect(find.text('Not set'), findsOneWidget);
  });

  testWidgets('texts and other details are shown as they are', (
    tester,
  ) async {
    for (final field in [EntryField.title, EntryField.body, EntryField.other]) {
      await pump(tester, field, 'Ship ${field.name}');
      expect(find.text('Ship ${field.name}'), findsOneWidget);
    }
  });

  testWidgets('labels go by their names', (tester) async {
    await pump(tester, EntryField.labels, 'hull,gone');
    // Known from the first frame on, before the definitions are read.
    expect(find.text('Hull, Unavailable label'), findsOneWidget);
  });

  testWidgets('labels stand in the order of their names, not of their ids', (
    tester,
  ) async {
    await pump(
      tester,
      EntryField.labels,
      'a,b,gone',
      labels: Stream.value([_label('b', 'airlock'), _label('a', 'Zenith')]),
    );
    await tester.pump();
    expect(find.text('airlock, Zenith, Unavailable label'), findsOneWidget);
  });

  testWidgets('a value that stands alone says what it is a value of', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2024, 3, 15, 10)), () async {
      for (final (field, raw, text) in [
        (EntryField.starred, 'true', 'Starred'),
        (EntryField.starred, null, 'Not starred'),
        (EntryField.private, 'true', 'Private'),
        (EntryField.private, 'false', 'Not private'),
        (EntryField.flag, 'import', 'Imported'),
        (EntryField.flag, 'none', 'No flag'),
        (EntryField.category, categoryMindfulness.id, categoryMindfulness.name),
        (EntryField.category, null, 'No category'),
        (EntryField.estimate, '7200000000', '2h'),
        (EntryField.estimate, null, 'No estimate'),
        (EntryField.labels, 'hull', 'Hull'),
        (EntryField.labels, null, 'No labels'),
        (EntryField.dueDate, '2024-03-15T00:00:00.000', 'Due today'),
        (EntryField.dueDate, null, 'No due date'),
        (EntryField.title, null, 'Without this text'),
        (EntryField.body, 'Seal the hatch', 'Seal the hatch'),
        (EntryField.priority, 'P1', 'High'),
      ]) {
        await pump(tester, field, raw, show: conflictPartValue);
        expect(find.text(text), findsOneWidget, reason: '$field $raw');
      }
      await pump(
        tester,
        EntryField.dueDate,
        '2024-04-02T00:00:00.000',
        show: conflictPartValue,
      );
      expect(find.textContaining(RegExp('Due: .*2')), findsOneWidget);
      await pump(
        tester,
        EntryField.dateFrom,
        '2024-03-15T09:00:00.000',
        show: conflictPartValue,
      );
      expect(find.textContaining(RegExp('Start: .*9:00')), findsOneWidget);
    });
  });

  test('which parts differ is said in a sentence', () {
    String sentence(
      List<EntryField> fields, {
      bool isTask = true,
      bool too = false,
      bool german = false,
    }) => conflictFieldsSentence(
      german ? AppLocalizationsDe() : AppLocalizationsEn(),
      fields,
      isTask: isTask,
      besidesValues: too,
    );
    const texts = [EntryField.title, EntryField.body];

    expect(sentence(texts), 'Title and description differ');
    expect(sentence(texts, isTask: false), 'Title and text differ');
    expect(sentence([EntryField.title], too: true), 'Title differs too');
    // Several on its own.
    expect(sentence([EntryField.other]), 'Other details differ');
    // German nouns keep their capital.
    expect(sentence(texts, german: true), contains('Titel und Beschreibung'));
  });
}
