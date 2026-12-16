import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/state/linked_from_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_card.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_image_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the "Linked from" section: the entries that link *to* `item`
/// (incoming links), watched via [linkedFromEntriesControllerProvider].
///
/// Container entities — projects and relationships — are always filtered out
/// (each links many tasks but is not useful context here), and tasks are
/// dropped too when `hideTaskEntries` is set. Images render as
/// [ModernJournalImageCard]; everything else as a [ModernJournalCard]. The
/// section hides entirely when nothing remains.
class LinkedFromEntriesWidget extends ConsumerWidget {
  const new(
    this.item, {
    this.hideTaskEntries = false,
    super.key,
  });

  final JournalEntity item;
  final bool hideTaskEntries;

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final provider = linkedFromEntriesControllerProvider(item.id);
    var items = ref.watch(provider).value ?? [];

    // Projects, relationships and goals link many tasks but are never
    // useful surfacing as "linked from" context on a task-detail view, so
    // they are filtered out unconditionally. A relationship and a goal each
    // have their own page, which the generic card here cannot route to.
    items = items
        .where(
          (e) =>
              e is! ProjectEntry && e is! RelationshipEntry && e is! GoalEntry,
        )
        .toList();

    if (hideTaskEntries) {
      items = items.where((e) => e is! Task).toList();
    }

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final color = context.colorScheme.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.messages.journalLinkedFromLabel,
          style: context.textTheme.titleSmall?.copyWith(color: color),
        ),
        ...List.generate(
          items.length,
          (int index) {
            final item = items.elementAt(index);
            return item.maybeMap(
              journalImage: (JournalImage image) {
                return Padding(
                  padding: const EdgeInsets.only(
                    left: AppTheme.spacingXSmall,
                    right: AppTheme.spacingXSmall,
                    bottom: AppTheme.spacingXSmall,
                  ),
                  child: ModernJournalImageCard(
                    item: image,
                    key: ValueKey(image.meta.id),
                  ),
                );
              },
              orElse: () {
                return Padding(
                  padding: const EdgeInsets.only(
                    left: AppTheme.spacingXSmall,
                    right: AppTheme.spacingXSmall,
                    bottom: AppTheme.spacingXSmall,
                  ),
                  child: ModernJournalCard(
                    item: item,
                    key: ValueKey(item.meta.id),
                    showLinkedDuration: true,
                    removeHorizontalMargin: true,
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
