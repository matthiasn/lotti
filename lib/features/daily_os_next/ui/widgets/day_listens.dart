import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';

/// The songs of a [DayLogKind.listening] entry. The first few stand for all of
/// them until they are unfolded, and then each leads to its page.
class DayListens extends StatelessWidget {
  const new(this.entry, {this.canFold = true, this.onOpen, super.key});

  final DayLogEntry entry;
  final bool canFold;

  /// Instead of going to the page of a listen, as where a sheet has to close first.
  final ValueChanged<ListenEntry>? onOpen;

  @override
  Widget build(BuildContext context) => FoldedWords(
    id: entry.id,
    words: entry.words,
    canFold: canFold,
    fullContent: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final listen in entry.listens)
          _Listen(
            listen,
            key: ValueKey(listen.meta.id),
            onOpen: () => switch (onOpen) {
              null => beamToNamed('/journal/${listen.meta.id}'),
              final onOpen => onOpen(listen),
            },
          ),
      ],
    ),
  );
}

class _Listen extends StatelessWidget {
  const new(this.listen, {required this.onOpen, super.key});

  final ListenEntry listen;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final quiet = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(tokens.radii.s),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.spacing.step9),
        child: Row(
          spacing: tokens.spacing.step3,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listen.data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FoldedWords.wordsStyle(context),
                  ),
                  if (listen.data.artist case final artist?)
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: quiet,
                    ),
                ],
              ),
            ),
            Text(
              formatClock(context, listen.meta.dateFrom),
              style: quiet.copyWith(fontFeatures: dayFigures),
            ),
          ],
        ),
      ),
    );
  }
}
