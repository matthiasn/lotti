import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

/// Who a document's text is from and how long ago it last changed — "Written by
/// Mistral Large 4, edited by you · 2 h ago" — led by where that model runs: a
/// phone, or the cloud. With [onTap] it opens what it sums up, the versions.
///
/// Empty until the versions are read; what it said stays while they are read
/// again.
class TaskDocumentByline extends ConsumerWidget {
  const new({
    required this.documentKey,
    required this.current,
    this.onTap,
    super.key,
  });

  final TaskDocumentKey documentKey;

  /// The version the document shows.
  final TaskDocumentVersionRef current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ink = tokens.colors.text.mediumEmphasis;
    final style = tokens.typography.styles.others.caption.copyWith(color: ink);
    final authors = ref.watch(taskDocumentAuthorsProvider(documentKey)).value;
    // The cloud wherever any of it was written there; the phone only where all
    // of it is known to have stayed here.
    final places = {
      if (authors != null && !authors.isWrittenByUser)
        authors.writer?.runsOnThisDevice,
      if (authors != null && authors.isChangedByModel)
        authors.changer?.runsOnThisDevice,
    };
    final isRemote = places.contains(false);
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.spacing.step2,
      children: [
        if (isRemote || places.isNotEmpty && !places.contains(null))
          Icon(
            modelPlaceIcon(runsOnThisDevice: !isRemote),
            size: IconSizes.s,
            color: ink,
          ),
        Flexible(
          child: Text(
            [
              if (authors != null) taskDocumentAuthorsLabel(messages, authors),
              // Kept on one line.
              relativeAgeOrDateLabel(
                messages,
                at: current.createdAt,
                now: clock.now(),
              ).replaceAll(' ', '\u00a0'),
            ].join(' · '),
            style: style,
          ),
        ),
        if (onTap != null)
          Icon(LottiIcons.chevronRight, size: IconSizes.s, color: ink),
      ],
    );
    if (onTap == null) return line;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radii.s),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TapTargets.compact),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: line,
        ),
      ),
    );
  }
}
