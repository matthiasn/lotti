import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:material_ui/material_ui.dart';

/// Localized display label for a conflict field, shared by the conflicts list,
/// the diff view and the combine toggles.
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
    EntryField.audioDuration => messages.conflictFieldDuration,
    EntryField.other => messages.conflictFieldOther,
  };
}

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
    case EntryField.title:
    case EntryField.body:
    case EntryField.audioDuration:
    case EntryField.other:
      return raw;
  }
}
