import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/ui/widgets/chapter_labels.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();
  String? label(ChapterWriteProblem? problem, [String? detail]) =>
      chapterProblemLabel(messages, (
        isWriting: false,
        problem: problem,
        detail: detail,
      ));

  test('every problem says something of its own, and none says nothing', () {
    expect(label(null), isNull);
    final said = {for (final it in ChapterWriteProblem.values) label(it)};
    expect(said, hasLength(ChapterWriteProblem.values.length));
    expect(said, isNot(contains(null)));
  });

  test("a failure shows the provider's own words where there are any", () {
    expect(
      label(ChapterWriteProblem.failed, 'Out of credit.'),
      'Out of credit.',
    );
    expect(
      label(ChapterWriteProblem.failed),
      messages.eventChaptersFailed,
    );
  });
}
