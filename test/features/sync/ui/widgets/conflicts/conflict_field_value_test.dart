import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late StreamController<List<CategoryDefinition>> categories;

  setUp(() {
    categories = StreamController<List<CategoryDefinition>>.broadcast();
    addTearDown(categories.close);
  });

  Future<void> pump(WidgetTester tester, EntryField field, String? raw) {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(
      () => cache.getCategoryById(categoryMindfulness.id),
    ).thenReturn(categoryMindfulness);
    return tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) =>
              Text(conflictFieldValue(context, ref, field, raw)),
        ),
        overrides: [
          entitiesCacheServiceProvider.overrideWithValue(cache),
          categoriesStreamProvider.overrideWith((ref) => categories.stream),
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
}
