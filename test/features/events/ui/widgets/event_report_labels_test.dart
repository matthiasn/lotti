import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/ui/widgets/event_report_labels.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();
  String? label(EventReportWriteProblem? problem, [String? detail]) =>
      eventReportProblemLabel(messages, (
        isWriting: false,
        problem: problem,
        detail: detail,
      ));

  test('every problem says something of its own, and none says nothing', () {
    expect(label(null), isNull);
    final said = {for (final it in EventReportWriteProblem.values) label(it)};
    expect(said, hasLength(EventReportWriteProblem.values.length));
    expect(said, isNot(contains(null)));
  });

  test("a failure shows the provider's own words where there are any", () {
    expect(
      label(EventReportWriteProblem.failed, 'Out of credit.'),
      'Out of credit.',
    );
    expect(
      label(EventReportWriteProblem.failed),
      messages.eventReportFailed,
    );
  });

  test("the account's refusal is said in the user's words", () {
    expect(
      label(
        EventReportWriteProblem.failed,
        'HTTP 402, ${LottiAiRefusal.limitReached.tag}',
      ),
      messages.lottiAiLimitReached,
    );
  });
}
