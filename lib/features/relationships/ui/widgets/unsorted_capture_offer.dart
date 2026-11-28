import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Offers to sort a voice note *Speak about Pip* saved but never finished
/// sorting ([UnsortedCaptures]) — the app was closed, or the sheet swiped
/// away, before its review: *Sort this* opens the sort and its review again,
/// *Keep as a voice note* stops asking.
///
/// Only for a marked voice note still on [entries], the person's timeline,
/// and only once it has words: one still without them carries the row's own
/// *Retry*, and the offer appears as soon as they land. With several, the
/// newest is offered. Renders nothing otherwise; [bottomGap] follows the
/// offer and is part of it, as on the post-call offer above it.
class UnsortedCaptureOffer extends ConsumerWidget {
  const UnsortedCaptureOffer({
    required this.relationshipId,
    required this.personName,
    required this.entries,
    required this.onSort,
    this.bottomGap = 0,
    super.key,
  });

  final String relationshipId;
  final String personName;
  final List<JournalEntity> entries;
  final void Function(JournalAudio audio) onSort;
  final double bottomGap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marked = ref.watch(unsortedCapturesProvider).value ?? const {};
    final audio = entries
        .whereType<JournalAudio>()
        .where(
          (audio) =>
              marked[audio.meta.id] == relationshipId &&
              (audio.entryText?.plainText.trim() ?? '').isNotEmpty,
        )
        .sortedBy((audio) => audio.meta.dateFrom)
        .lastOrNull;
    if (audio == null) return const SizedBox.shrink();

    final tokens = context.designTokens;
    final messages = context.messages;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: DesignSystemSectionCard(
        key: const ValueKey('person-unsorted-capture-offer'),
        padding: EdgeInsets.all(tokens.spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const DesignSystemTimelineTile(icon: LottiIcons.mic),
                SizedBox(width: tokens.spacing.step3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        messages.relationshipCaptureUnsortedTitle(personName),
                        style: tokens.typography.styles.subtitle.subtitle1
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                      SizedBox(height: tokens.spacing.step1),
                      Text(
                        relationshipTimestampLabelOf(
                          context,
                          audio.meta.dateFrom,
                        ),
                        style: relationshipTimestampStyle(
                          tokens,
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.cardItemSpacing),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                children: [
                  DesignSystemButton(
                    key: const ValueKey('person-unsorted-capture-keep'),
                    label: messages.relationshipCaptureKeepVoiceNote,
                    variant: DesignSystemButtonVariant.quiet,
                    // Not awaited: the notifier logs its own failures and
                    // never throws.
                    onPressed: () => ref
                        .read(unsortedCapturesProvider.notifier)
                        .remove(audio.meta.id),
                  ),
                  DesignSystemButton(
                    key: const ValueKey('person-unsorted-capture-sort'),
                    label: messages.relationshipSortThis,
                    onPressed: () => onSort(audio),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
