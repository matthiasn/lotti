import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/ui/widgets/event_summary_card.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The compact, photo-led representation of an event when it appears inside
/// another entry's linked list (e.g. a task's timeline). Resolves the event's
/// cover and metadata the same way the detail page does — so the card and the
/// detail never disagree, including the date label measured against
/// `clock.now()` — and taps through to the dedicated event page, or to
/// [onTap] when the host needs to leave first.
class LinkedEventCard extends ConsumerWidget {
  const new({required this.event, this.onTap, super.key});

  final JournalEvent event;

  /// What a tap does instead of opening the event's page: a surface that
  /// must close before the page shows, say.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = ref.watch(
      resolvedOutgoingLinkedEntriesProvider(event.meta.id),
    );
    final category = getIt<EntitiesCacheService>().getCategoryById(
      event.meta.categoryId,
    );
    final documentsDirectory = getIt<Directory>().path;

    // The links' own times order the default cover, as on the event page.
    final linkedAt = earliestLinkTimes([
      for (final link
          in ref.watch(linkedEntriesControllerProvider(event.meta.id)).value ??
              const <EntryLink>[])
        (link.toId, link.createdAt),
    ]);

    final data = eventDetailDataFromEntities(
      event: event,
      linked: linked,
      linkedAt: linkedAt,
      now: clock.now(),
      locale: Localizations.localeOf(context).toString(),
      categoryColor: colorFromCssHex(category?.color),
      categoryName: category?.name,
      fallbackTitle: context.messages.entryTypeLabelJournalEvent,
      formatTime: (moment) => TimeOfDay.fromDateTime(moment).format(context),
      imageProviderFor: (image) => FileImage(
        File(getFullImagePath(image, documentsDirectory: documentsDirectory)),
      ),
    );

    return EventSummaryCard(
      data: data.card,
      onTap: onTap ?? () => beamToNamed('/events/${event.meta.id}'),
    );
  }
}
