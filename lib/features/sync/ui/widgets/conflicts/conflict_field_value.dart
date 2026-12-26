import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_detail_text.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:material_ui/material_ui.dart';

/// Localized display label for a conflict field, shared by the conflicts list,
/// and the conflict page.
String conflictFieldLabel(EntryField field, AppLocalizations messages) {
  return switch (field) {
    EntryField.title => messages.conflictFieldTitle,
    EntryField.body => messages.conflictFieldBody,
    EntryField.category => messages.conflictFieldCategory,
    EntryField.dateFrom => messages.conflictFieldStart,
    EntryField.dateTo => messages.conflictFieldEnd,
    EntryField.starred => messages.conflictFieldStarred,
    EntryField.private => messages.conflictFieldPrivate,
    EntryField.flag => messages.conflictFieldFlag,
    EntryField.status => messages.conflictFieldStatus,
    EntryField.priority => messages.conflictFieldPriority,
    EntryField.estimate => messages.conflictFieldEstimate,
    EntryField.dueDate => messages.conflictFieldDueDate,
    EntryField.labels => messages.taskMetaLabelsLabel,
    EntryField.audioDuration => messages.conflictFieldDuration,
    _ => entryDetailLabel(field, messages),
  };
}

/// Which [fields] differ, as a sentence: "Title and description differ", or
/// "differ too" where other values already stand [besidesValues].
String conflictFieldsSentence(
  AppLocalizations messages,
  List<EntryField> fields, {
  required bool isTask,
  required bool besidesValues,
}) {
  // German capitalises its nouns; elsewhere only the first one opens the
  // sentence.
  final keepsCase = messages.localeName.startsWith('de');
  final labels = [
    for (final (i, field) in fields.indexed)
      if (conflictPartLabel(field, messages, isTask: isTask) case final label)
        if (i == 0 || keepsCase) label else lowerFirst(label),
  ];
  final names = labels.length == 1
      ? labels.single
      : messages.conflictListFieldsJoin(
          labels.take(labels.length - 1).join(', '),
          labels.last,
        );
  // "Other details" is several on its own.
  final count = fields.length == 1 && fields.single == EntryField.other
      ? 2
      : fields.length;
  return besidesValues
      ? messages.conflictListFieldsDifferToo(count, names)
      : messages.conflictListFieldsDiffer(count, names);
}

/// [conflictFieldLabel], with a task's text called its description and an
/// entry's its text.
String conflictPartLabel(
  EntryField field,
  AppLocalizations messages, {
  required bool isTask,
}) => field != EntryField.body
    ? conflictFieldLabel(field, messages)
    : isTask
    ? messages.conflictFieldDescription
    : messages.entryTypeLabelJournalEntry;

String lowerFirst(String value) =>
    value.isEmpty ? value : value[0].toLowerCase() + value.substring(1);

/// Localizes/formats the canonical value strings the diff engine emits, for
/// the conflicts list and the conflict page alike. A category follows its name;
/// one that is deleted, or private while private entries are hidden, reads as
/// unavailable, never as its id.
String conflictFieldValue(
  BuildContext context,
  WidgetRef ref,
  EntryField field,
  String? raw,
) {
  final messages = context.messages;
  if (raw == null || raw.isEmpty) return messages.conflictValueAbsent;
  switch (field) {
    case EntryField.starred:
    case EntryField.private:
      return raw == 'true'
          ? messages.conflictValueYes
          : messages.conflictValueNo;
    case EntryField.flag:
      return switch (raw) {
        'import' => messages.conflictFlagImport,
        'followUpNeeded' => messages.conflictFlagFollowUp,
        _ => messages.conflictFlagNone,
      };
    case EntryField.dateFrom:
    case EntryField.dateTo:
      final parsed = DateTime.tryParse(raw);
      if (parsed == null) return raw;
      // The device's date order and its own clock: a conflict over a
      // timestamp is unreadable if the two sides are shown in a format the
      // reader does not use.
      return deviceTimestampLabel(context, parsed);
    case EntryField.status:
      // `DB STRING` or `DB STRING: reason` (blocked, on hold).
      final separator = raw.indexOf(statusReasonSeparator);
      final status = taskStatusFromString(
        separator < 0 ? raw : raw.substring(0, separator),
      ).localizedLabel(context);
      return separator < 0
          ? status
          : '$status$statusReasonSeparator'
                '${raw.substring(separator + statusReasonSeparator.length)}';
    case EntryField.priority:
      return taskPriorityFromString(raw).localizedLabel(context);
    case EntryField.estimate:
      final micros = int.tryParse(raw);
      if (micros == null) return raw;
      final estimate = Duration(microseconds: micros);
      // As the task page shows an estimate when it is whole minutes; to the
      // second, or below, when it is not — the comparison is exact, so two
      // sides that differ must never read the same.
      if (estimate.inMicroseconds % Duration.microsecondsPerMinute == 0) {
        return formatRangeDuration(estimate);
      }
      return estimate.inMicroseconds % Duration.microsecondsPerSecond == 0
          ? formatDuration(estimate)
          : estimate.toString();
    case EntryField.dueDate:
      final parsed = DateTime.tryParse(raw);
      return parsed == null ? raw : deviceDateLabel(context, parsed);
    case EntryField.category:
      final categories = ref.watch(categoriesStreamProvider).value;
      final category = categories == null
          // Not read yet: the cache spares the first frame a wrong name.
          ? ref.watch(entitiesCacheServiceProvider)?.getCategoryById(raw)
          : categories.firstWhereOrNull((category) => category.id == raw);
      return category?.name ?? messages.projectsUnavailableCategory;
    case EntryField.labels:
      return [
        for (final label in conflictLabels(ref, raw))
          label?.name ?? messages.conflictLabelUnavailable,
      ].join(', ');
    case EntryField.title:
    case EntryField.body:
    case EntryField.audioDuration:
    case EntryField.other:
      return raw;
    // ignore: no_default_cases
    default:
      return entryDetailText(context, ref, field, raw);
  }
}

/// The labels in a raw [EntryField.labels] value, by name; `null` for one that
/// is deleted, or private while private entries are hidden.
List<LabelDefinition?> conflictLabels(WidgetRef ref, String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final labels = ref.watch(labelsStreamProvider).value;
  final cache = ref.watch(entitiesCacheServiceProvider);
  String keyOf(LabelDefinition? label) => label?.name.toLowerCase() ?? '\uffff';
  return [
    for (final id in raw.split(labelIdSeparator))
      // Not read yet: the cache spares the first frame a wrong name.
      if (labels == null)
        cache?.getLabelById(id)
      else
        labels.firstWhereOrNull((label) => label.id == id),
  ]..sort((a, b) => keyOf(a).compareTo(keyOf(b)));
}

/// What a value of the merged entry says by itself, without the name of its
/// field beside it: "Due today", "Not starred", "No estimate".
String conflictPartValue(
  BuildContext context,
  WidgetRef ref,
  EntryField field,
  String? raw,
) {
  final messages = context.messages;
  final isSet = raw != null && raw.isNotEmpty;
  String value() => conflictFieldValue(context, ref, field, raw);
  return switch (field) {
    EntryField.starred =>
      raw == 'true'
          ? messages.conflictFieldStarred
          : messages.conflictValueNotStarred,
    EntryField.private =>
      raw == 'true'
          ? messages.conflictFieldPrivate
          : messages.conflictValueNotPrivate,
    EntryField.flag =>
      isSet && raw != EntryFlag.none.name
          ? value()
          : messages.conflictValueNoFlag,
    EntryField.category => isSet ? value() : messages.conflictValueNoCategory,
    EntryField.estimate => isSet ? value() : messages.taskNoEstimateLabel,
    EntryField.labels => isSet ? value() : messages.conflictValueNoLabels,
    EntryField.dueDate => switch (DateTime.tryParse(raw ?? '')) {
      null => messages.taskNoDueDateLabel,
      final day when DateUtils.isSameDay(day, clock.now()) =>
        messages.taskDueToday,
      final day => messages.taskDueDateWithDate(deviceDateLabel(context, day)),
    },
    EntryField.dateFrom ||
    EntryField.dateTo => '${conflictFieldLabel(field, messages)}: ${value()}',
    EntryField.title ||
    EntryField.body => isSet ? raw : messages.conflictListTextMissing,
    EntryField.status ||
    EntryField.priority ||
    EntryField.audioDuration ||
    EntryField.other => value(),
    _ => entryDetailPhrase(field, messages, raw, value()),
  };
}
