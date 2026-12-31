import 'package:lotti/features/ai/util/lotti_ai_refusal_message.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// Why the last try wrote nothing, in the provider's own words where it said
/// something; null when nothing went wrong.
String? eventReportProblemLabel(
  AppLocalizations messages,
  EventReportWriting writing,
) => switch (writing.problem) {
  null => null,
  EventReportWriteProblem.noModel => messages.eventReportNoModel,
  EventReportWriteProblem.nothingNew => messages.eventReportNothingNew,
  EventReportWriteProblem.changed => messages.eventReportChanged,
  EventReportWriteProblem.failed =>
    lottiAiRefusalMessage(messages, writing.detail) ??
        writing.detail ??
        messages.eventReportFailed,
};
