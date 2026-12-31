import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:lotti/features/ai/ui/speech_language_name.dart';
import 'package:lotti/l10n/app_localizations.dart';

import '../../../widget_test_utils.dart';

void main() {
  Future<BuildContext> contextOf(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      makeTestableWidget(
        Builder(
          builder: (built) {
            context = built;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return context;
  }

  testWidgets('every TinyASR language has the name its model has', (
    tester,
  ) async {
    final context = await contextOf(tester);
    for (final model in tinyAsrModels) {
      expect(speechLanguageName(context, model.tag), model.language);
    }
  });

  test('languages have their own names, not those of a country or people', () {
    final italian = lookupAppLocalizations(const Locale('it'));
    expect(
      [
        italian.taskLanguageGreek,
        italian.taskLanguageSwedish,
        italian.taskLanguageHungarian,
      ],
      ['Greco', 'Svedese', 'Ungherese'],
    );
    final swedish = lookupAppLocalizations(const Locale('sv'));
    expect(
      [swedish.taskLanguageCroatian, swedish.taskLanguageVietnamese],
      ['Kroatiska', 'Vietnamesiska'],
    );
  });

  testWidgets('an unknown language is shown by its tag', (tester) async {
    final context = await contextOf(tester);
    expect(speechLanguageName(context, 'yue'), 'Cantonese');
    expect(speechLanguageName(context, 'tlh'), 'tlh');
  });

  testWidgets('names are in order without regard to accents', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('yue');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final names = [
      for (final entry in tinyAsrLanguagesByName(await contextOf(tester)))
        entry.name,
    ];
    expect(names.first, 'Cantonese');
    expect(names.skip(1), orderedEquals([...names.skip(1)]..sort()));
    expect(names, hasLength(tinyAsrModels.length));
  });
}
