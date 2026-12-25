import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

Future<String> _valueOf(
  WidgetTester tester,
  EntryField field,
  String? raw, {
  EntitiesCacheService? definitions,
}) async {
  late String value;
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Builder(
        builder: (context) {
          value = conflictFieldValue(
            context,
            field,
            raw,
            definitions: definitions,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return value;
}

void main() {
  testWidgets('a category goes by its name, never by its id', (tester) async {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(
      () => cache.getCategoryById(categoryMindfulness.id),
    ).thenReturn(categoryMindfulness);

    expect(
      await _valueOf(
        tester,
        EntryField.category,
        categoryMindfulness.id,
        definitions: cache,
      ),
      categoryMindfulness.name,
    );
    expect(
      await _valueOf(tester, EntryField.category, 'gone', definitions: cache),
      'Deleted category',
    );
    expect(
      await _valueOf(tester, EntryField.category, null, definitions: cache),
      'Not set',
    );
  });

  testWidgets('a title is shown as it is', (tester) async {
    expect(await _valueOf(tester, EntryField.title, 'Ship'), 'Ship');
  });
}
