import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/ui/widgets/photo_strip.dart';
import 'package:lotti/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

void main() {
  late Directory documents;

  setUp(() async {
    documents = Directory.systemTemp.createTempSync('photo_strip_');
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(documents),
    );
  });

  tearDown(() async {
    await tearDownTestGetIt();
    documents.deleteSync(recursive: true);
  });

  final photos = [
    for (var i = 0; i < 6; i++)
      testImageEntry.copyWith(meta: testImageEntry.meta.copyWith(id: 'p$i')),
  ];
  Finder thumbnail(int i) => find.byKey(ValueKey('timeline-photo-p$i'));

  testWidgets('four show by default, the last with how many more; each opens '
      'its own photo even before its file arrived', (tester) async {
    final opened = <JournalImage>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        PhotoStrip(photos: photos, onOpen: opened.add),
      ),
    );

    expect(thumbnail(3), findsOneWidget);
    expect(thumbnail(4), findsNothing);
    expect(find.text('+2'), findsOneWidget);

    await tester.tap(thumbnail(2));
    expect(opened, [photos[2]]);
  });

  testWidgets('without a limit every photo shows and none is counted', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        PhotoStrip(photos: photos, limit: null, onOpen: (_) {}),
      ),
    );

    expect(thumbnail(5), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
  });
}
