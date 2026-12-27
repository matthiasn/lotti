import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/social_post_likes.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../classes/social_post_fixtures.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late MockPersistenceLogic persistence;
  late SocialPostEntry stored;
  late bool isWritable;

  setUp(() async {
    await setUpTestGetIt();
    persistence = MockPersistenceLogic();
    isWritable = true;
    when(() => persistence.updateEntity(any(), any())).thenAnswer((call) async {
      if (!isWritable) return false;
      final change =
          call.positionalArguments[1]
              as JournalEntity? Function(JournalEntity stored);
      stored = change(stored)! as SocialPostEntry;
      return true;
    });
  });
  tearDown(tearDownTestGetIt);

  /// The post [likes], with the sheet open.
  Future<void> open(WidgetTester tester, {int? likes}) async {
    final post = socialPostEntry(
      data: SocialPostData(platform: SocialPlatform.facebook, likes: likes),
    );
    // Changed on another device meanwhile.
    stored = post.copyWith(data: post.data.copyWith(place: 'Nuuk'));
    await tester.pumpWidget(
      makeTestableWidget(
        Material(child: SocialPostLikes(post)),
        overrides: [persistenceLogicProvider.overrideWithValue(persistence)],
      ),
    );
    await tester.tap(find.byType(SocialPostLikes));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('a post without likes gets them, and keeps all else', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Add likes'), findsOneWidget);
    await enter(tester, ' 1,234 ');

    expect(stored.data.likes, 1234);
    expect(stored.data.place, 'Nuuk');
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('the number there is can be changed, and taken away', (
    tester,
  ) async {
    await open(tester, likes: 27);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '27',
    );
    await enter(tester, '0');
    expect(stored.data.likes, 0);

    await tester.pumpWidget(const SizedBox());
    await open(tester, likes: 27);
    await enter(tester, '');
    expect(stored.data.likes, isNull);
  });

  testWidgets('what is no whole number is not saved, and says so', (
    tester,
  ) async {
    await open(tester, likes: 27);
    for (final text in ['many', '-3', '1.2K', '12.5']) {
      await enter(tester, text);
      expect(find.text('Enter a whole number.'), findsOneWidget, reason: text);
    }
    expect(stored.data.likes, 27);

    await tester.enterText(find.byType(TextField), '28');
    await tester.pump();
    expect(find.text('Enter a whole number.'), findsNothing);
  });

  testWidgets('a save that failed keeps the number to try again', (
    tester,
  ) async {
    isWritable = false;
    await open(tester);
    await enter(tester, '12');
    expect(
      find.text("That didn't save — please try again."),
      findsOneWidget,
    );
    expect(find.text('12'), findsOneWidget);

    isWritable = true;
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(stored.data.likes, 12);
    expect(find.byType(TextField), findsNothing);
  });
}
