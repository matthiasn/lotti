import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the line's parts by.
abstract final class TaskDocumentVersionLineKeys {
  static const tag = Key('task-document-version-line-tag');
  static const author = Key('task-document-version-line-author');
  static const current = Key('task-document-version-line-current');
}

/// Which version this is and where it came from, the one way everywhere a
/// version is named — the document page, an opened version in History and
/// the review's header: its number as an outlined tag ("v2"), then who wrote
/// it and how long ago ("Written by Mistral Large 4 · 2 h ago",
/// [taskDocumentAuthorLine]). Neutral throughout: the agent's violet stays
/// on its spark.
class TaskDocumentVersionLine extends ConsumerWidget {
  const new({
    required this.version,
    this.current = false,
    this.exactTime = false,
    super.key,
  });

  final TaskDocumentVersionEntry version;

  /// Says the document shows this version, with History's own "Current"
  /// tag — where that is not already plain, as in a review, which asks
  /// nothing but leaves "is this one live?" open without it.
  final bool current;

  /// Names the date and time it was written instead of how long ago that is,
  /// for the history.
  final bool exactTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final model = watchTaskDocumentModel(ref, version)?.name;
    final ink = tokens.colors.text.mediumEmphasis;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DsPill(
          key: TaskDocumentVersionLineKeys.tag,
          variant: DsPillVariant.outline,
          shape: DsPillShape.tag,
          color: ink,
          label: messages.taskDocumentsVersion(version.data.number),
        ),
        SizedBox(width: tokens.spacing.step3),
        Flexible(
          child: Text(
            exactTime
                ? taskDocumentAuthorAndTime(context, version, model: model)
                : taskDocumentAuthorLine(
                    messages,
                    version,
                    now: clock.now(),
                    model: model,
                  ),
            key: TaskDocumentVersionLineKeys.author,
            style: tokens.typography.styles.others.caption.copyWith(
              color: ink,
            ),
          ),
        ),
        if (current) ...[
          SizedBox(width: tokens.spacing.step3),
          DsPill(
            key: TaskDocumentVersionLineKeys.current,
            variant: DsPillVariant.outline,
            shape: DsPillShape.tag,
            color: ink,
            label: messages.taskDocumentsCurrent,
          ),
        ],
      ],
    );
  }
}
