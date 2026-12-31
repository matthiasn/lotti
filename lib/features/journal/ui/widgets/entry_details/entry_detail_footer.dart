import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/duration_widget.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Footer below an entry's body: the timer/[DurationWidget] for text entries
/// and — when the entry's map is toggled on — a map of its geolocation with the
/// names of the place under it.
///
/// Saving is no longer here: the save action lives in the editor toolbar
/// (always present while editing), so the footer carries only read-only chrome.
class EntryDetailFooter extends ConsumerWidget {
  const new({
    required this.entryId,
    required this.linkedFrom,
    super.key,
  });

  final String entryId;
  final JournalEntity? linkedFrom;

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final provider = entryControllerProvider(entryId);
    final entryState = ref.watch(provider).value;
    final entry = entryState?.entry;

    if (entry == null) {
      return const SizedBox.shrink();
    }

    final showMap = entryState?.showMap ?? false;
    final tokens = context.designTokens;

    // A summary entry with no duration collapses the footer entirely (rather
    // than reserving an empty band) so it never adds dead space under a card.
    final hasDuration = entry is JournalEntry;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDuration) ...[
          // A hairline seam separates the reading surface from its metadata
          // footer, so the duration line reads as chrome rather than as one
          // more sentence of the entry.
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
            child: Divider(
              height: 1,
              thickness: 1,
              color: tokens.colors.decorative.level01,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
            // Duration sits left under the content gutter.
            child: DurationWidget(item: entry, linkedFrom: linkedFrom),
          ),
        ],
        if (showMap)
          Padding(
            padding: EdgeInsets.only(
              top: tokens.spacing.step1,
              bottom: tokens.spacing.step3,
            ),
            child: MapWidget(locations: [?entry.geolocation]),
          ),
        if (showMap && entry.geolocation != null) _PlaceLine(entryId),
      ],
    );
  }
}

final StreamProviderFamily<List<String>, String> _placeProvider = StreamProvider
    .autoDispose
    .family<List<String>, String>(
      (ref, entryId) => ref.watch(journalDbProvider).watchPlace(entryId),
      name: 'entryPlaceProvider',
    );

/// "Ushuaia, Tierra del Fuego, Argentina", without the town where none
/// is near, and nothing far out at sea.
class _PlaceLine extends ConsumerWidget {
  const new(this.entryId);

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(_placeProvider(entryId)).value ?? const [];
    if (names.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final color = tokens.colors.text.mediumEmphasis;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.step3),
      // The licences of the names and the borders ask for the credit.
      child: Tooltip(
        message: context.messages.entryPlaceCredit,
        child: Row(
          spacing: tokens.spacing.step2,
          children: [
            Icon(LottiIcons.location, size: tokens.spacing.step5, color: color),
            Expanded(
              child: Text(
                names.join(', '),
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
