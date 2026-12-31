import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/documents/state/document_trail.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

/// Who wrote [version], in words: the user by hand, the user restoring an
/// older version, or [model] (`watchTaskDocumentModel`), led by what a default
/// writing skill made the text — "Spec · Written by Mistral Large 4". Where no
/// model is on record it says that.
String taskDocumentAuthorship(
  AppLocalizations messages,
  TaskDocumentVersionEntry version, {
  String? model,
}) {
  final data = version.data;
  if (data.restoredFromVersionId != null) {
    return messages.taskDocumentsRestoredByYou;
  }
  if (data.author == TaskDocumentAuthor.user) {
    return messages.taskDocumentsWrittenByYou;
  }
  final kind = switch (data.skillId) {
    final String id =>
      documentSkillDefaultName(messages, id) ?? _retiredSkillName(messages, id),
    null => null,
  };
  return [
    ?kind,
    messages.taskDocumentsWrittenByModel(
      model ?? messages.taskDocumentsModelUnknown,
    ),
  ].join(' · ');
}

/// The model that wrote [version], for [taskDocumentAuthorship];
/// null for one the user wrote, or while nothing says which it was.
TaskDocumentModel? watchTaskDocumentModel(
  WidgetRef ref,
  TaskDocumentVersionEntry version,
) => version.data.author == TaskDocumentAuthor.user
    ? null
    : ref
          .watch(
            taskDocumentModelProvider((
              versionId: version.id,
              modelId: version.data.modelId,
            )),
          )
          .value;

/// Who a document's text is from, in words: the model or the user that wrote
/// it, and whoever changed it since — "Written by Mistral Large 4, edited by
/// you".
String taskDocumentAuthorsLabel(
  AppLocalizations messages,
  TaskDocumentAuthors authors,
) {
  String name(TaskDocumentModel? model) =>
      model?.name ?? messages.taskDocumentsModelUnknown;
  if (authors.isWrittenByUser) {
    return authors.isChangedByModel
        ? messages.taskDocumentsWrittenByYouChangedByModel(
            name(authors.changer),
          )
        : messages.taskDocumentsWrittenByYou;
  }
  final writer = name(authors.writer);
  return switch ((authors.isChangedByModel, authors.isEditedByUser)) {
    (false, false) => messages.taskDocumentsWrittenByModel(writer),
    (false, true) => messages.taskDocumentsWrittenByModelEditedByYou(writer),
    (true, false) => messages.taskDocumentsWrittenByModelChangedByModel(
      writer,
      name(authors.changer),
    ),
    (true, true) => messages.taskDocumentsWrittenByModelChangedByModelAndYou(
      writer,
      name(authors.changer),
    ),
  };
}

/// What a step of a document's history did, in words: the version it brought
/// back, the agent's own line on it, else what can be told from the texts — a
/// new title, how much changed, what was read for it.
String documentTrailLabel(AppLocalizations messages, DocumentTrailStep step) {
  final data = step.version.data;
  if (step.restoredNumber case final number?) {
    return messages.documentHistoryRestored(number);
  }
  if (step.isFirst) return messages.documentHistoryFirst;
  final summary = data.changeSummary?.trim() ?? '';
  final parts = [
    if (data.title case final title?) messages.documentHistoryRenamed(title),
    if (summary.isNotEmpty)
      summary
    else ...[
      if (step.addedSources > 0)
        messages.documentHistoryAddedSources(step.addedSources),
      if (step.confirmed > 0) messages.documentHistoryConfirmed(step.confirmed),
      if (step.stats case final stats?) ...[
        if (stats.added > 0)
          messages.documentHistoryParagraphsAdded(stats.added),
        if (stats.removed > 0)
          messages.documentHistoryParagraphsRemoved(stats.removed),
        if (stats.rewritten > 0)
          messages.documentHistoryParagraphsRewritten(stats.rewritten),
      ],
    ],
  ];
  return parts.isEmpty ? messages.documentHistoryUnchanged : parts.join(' · ');
}

/// Who wrote [version] and how long ago — "Written by you · 2 h ago" — for
/// a line that stands beside the version's number rather than repeating it.
String taskDocumentAuthorLine(
  AppLocalizations messages,
  TaskDocumentVersionEntry version, {
  required DateTime now,
  String? model,
}) =>
    '${taskDocumentAuthorship(messages, version, model: model)} · '
    '${relativeAgeOrDateLabel(messages, at: version.meta.createdAt, now: now)}';

/// Who wrote [version] and exactly when, in the device's own convention.
String taskDocumentAuthorAndTime(
  BuildContext context,
  TaskDocumentVersionEntry version, {
  String? model,
}) =>
    '${taskDocumentAuthorship(context.messages, version, model: model)} · '
    '${deviceTimestampLabel(context, version.meta.createdAt)}';

/// The name of a writing skill that no longer ships, for the documents it
/// wrote before it was retired.
String? _retiredSkillName(AppLocalizations messages, String id) => switch (id) {
  retiredDesignPromptSkillId => messages.designPromptGenerationCardTitle,
  retiredResearchPromptSkillId => messages.researchPromptGenerationCardTitle,
  _ => null,
};

/// What [version]'s text is, for under [document]'s title: what the writing
/// skill said of it, else what was said of a hand-written version after it
/// was saved ([TaskDocumentData.description], only for the version it
/// names) — or null when there is neither, or the line gives the title
/// back: a line that repeats the title says nothing.
String? taskDocumentOneLiner(
  TaskDocumentEntry document,
  TaskDocumentVersionEntry? version,
) {
  final description = document.data.description;
  final oneLiner =
      (version?.data.oneLiner ??
              (version != null && description?.versionId == version.id
                  ? description?.oneLiner
                  : null))
          ?.trim();
  if (oneLiner == null || oneLiner.isEmpty) return null;
  String words(String text) => text.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
    '',
  );
  return words(oneLiner) == words(document.data.title) ? null : oneLiner;
}

/// The summary written of [version]'s text, by its writing skill or
/// afterwards: what a row falls back to where there is no one-liner. Null
/// when nobody wrote one.
String? taskDocumentWrittenSummary(
  TaskDocumentEntry document,
  TaskDocumentVersionEntry? version,
) {
  final description = document.data.description;
  final summary =
      (version?.data.summary ??
              (version != null && description?.versionId == version.id
                  ? description?.summary
                  : null))
          ?.trim();
  return summary == null || summary.isEmpty ? null : summary;
}

/// [taskDocumentOneLiner] of a document and the version it shows, read
/// together: the line of the version read last stays while the next one
/// loads.
///
/// A description sits on the document and names its version, so it can
/// arrive before that version is read. Computed beside the version, the line
/// of the earlier version would be gone for that moment — the description
/// no longer names it — and the row would fall back to who wrote it and
/// when. Being a future over the version's own, this keeps what it said
/// until the next version is there.
final FutureProviderFamily<String?, TaskDocumentKey>
taskDocumentShownOneLinerProvider = FutureProvider.autoDispose
    .family<String?, TaskDocumentKey>((ref, key) async {
      final document = ref.watch(taskDocumentProvider(key));
      final version = await ref.watch(
        taskDocumentCurrentVersionProvider(key).future,
      );
      return document == null ? null : taskDocumentOneLiner(document, version);
    }, name: 'taskDocumentShownOneLinerProvider');

/// The line under [document]'s title for a widget that shows [version]:
/// [taskDocumentShownOneLinerProvider] once it has said anything, so the
/// line stays through a reload, and [taskDocumentOneLiner] of what the
/// widget holds before that, so a first build shows the line with the
/// version rather than a frame after it.
String? watchTaskDocumentOneLiner(
  WidgetRef ref, {
  required TaskDocumentKey key,
  required TaskDocumentEntry document,
  required TaskDocumentVersionEntry? version,
}) {
  final shown = ref.watch(taskDocumentShownOneLinerProvider(key));
  return shown.hasValue ? shown.value : taskDocumentOneLiner(document, version);
}

/// When [document] was last closed, and whether it was changed since; null for a
/// draft.
String? documentClosedLabel(
  AppLocalizations messages,
  TaskDocumentData document,
) {
  final closing = document.closing;
  if (closing == null) return null;
  final date = DateFormat.yMMMd(
    messages.localeName,
  ).format(closing.closedAt.toLocal());
  return document.isClosed
      ? messages.eventReportClosedOn(date)
      : messages.eventReportClosedOnChanged(date);
}
