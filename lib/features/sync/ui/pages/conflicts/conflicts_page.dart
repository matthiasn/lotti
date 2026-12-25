import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/state/conflict_page_controller.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_list_item.dart';
import 'package:lotti/features/sync/ui/widgets/sync_list_scaffold.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

enum _ConflictListFilter {
  unresolved,
  resolved,
}

/// The conflicts list as a desktop settings panel: the pane's breadcrumb
/// names it, so it drops its title bar and keeps the pinned filters.
class ConflictsBody extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const ConflictsPage(showTitle: false);
}

class ConflictsPage extends ConsumerStatefulWidget {
  const new({this.showTitle = true, super.key});

  /// See [SyncListScaffold.showTitle].
  final bool showTitle;

  @override
  ConsumerState<ConflictsPage> createState() => _ConflictsPageState();
}

/// The route of the conflicts list.
const conflictsPath = '/settings/advanced/conflicts';

/// The route of an entry in conflict. The page starts with its oldest open
/// version; a link may still name another with `?version=` (ADR 0092).
String conflictDetailPath(String entryId) =>
    Uri(path: '$conflictsPath/$entryId').toString();

class _ConflictsPageState extends ConsumerState<ConflictsPage> {
  late final JournalDb _db = ref.read(journalDbProvider);

  late final Stream<List<ConflictGroup>> _stream = _watchGroups();

  /// The entries of the last list, to notice one that changes while it shows:
  /// an edit made here moves this device's version, but no conflict row.
  Set<String> _listed = const {};

  /// The last open row, which carries the line that closes the list.
  ConflictGroup? _lastOpen;

  Stream<List<ConflictGroup>> _watchGroups() {
    final entryChanges = ref
        .read(updateNotificationsProvider)
        .updateStream
        .where((ids) => ids.any(_listed.contains))
        .startWith(const {});
    return Rx.combineLatest3(
      _db.watchConflicts(ConflictStatus.unresolved),
      _db.watchConflicts(ConflictStatus.resolved),
      entryChanges,
      (unresolved, resolved, _) => [...unresolved, ...resolved],
    ).asyncMap(_groupsOf);
  }

  Future<List<ConflictGroup>> _groupsOf(List<Conflict> conflicts) async {
    _listed = {for (final conflict in conflicts) conflict.id};
    final (stored, ownHost) = await (
      _db.journalEntityMapForIdsIncludingDeleted(_listed),
      ref.read(vectorClockServiceProvider).getHost(),
    ).wait;
    final groups = groupConflicts(conflicts, stored: stored, ownHost: ownHost);
    _lastOpen = groups.lastWhereOrNull(
      (group) => group.status == ConflictStatus.unresolved,
    );
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    // The user has just worked through the list.
    final hasSettled = ref.watch(lastSettledConflictProvider) != null;
    final filters = <_ConflictListFilter, SyncFilterOption<ConflictGroup>>{
      _ConflictListFilter.unresolved: SyncFilterOption<ConflictGroup>(
        labelBuilder: (ctx) => ctx.messages.conflictsUnresolved,
        predicate: (group) => group.status == ConflictStatus.unresolved,
        icon: LottiIcons.warning,
        hideCountWhenZero: true,
        countAccentColor: colors.alert.warning.ink,
      ),
      _ConflictListFilter.resolved: SyncFilterOption<ConflictGroup>(
        labelBuilder: (ctx) => ctx.messages.conflictsResolved,
        predicate: (group) => group.status == ConflictStatus.resolved,
        icon: LottiIcons.verified,
        showCount: false,
      ),
    };

    return SyncListScaffold<ConflictGroup, _ConflictListFilter>(
      title: context.messages.settingsConflictsTitle,
      subtitle: context.messages.settingsSyncConflictsSubtitle,
      showTitle: widget.showTitle,
      stream: _stream,
      filters: filters,
      initialFilter: _ConflictListFilter.unresolved,
      emptyIcon: LottiIcons.verified,
      emptyTitleBuilder: (ctx) => hasSettled
          ? ctx.messages.conflictsDoneTitle
          : ctx.messages.conflictsEmptyTitle,
      emptyDescriptionBuilder: (ctx) => hasSettled
          ? ctx.messages.conflictsDoneDescription
          : ctx.messages.conflictsEmptyDescription,
      countSummaryBuilder: (ctx, label, count) =>
          ctx.messages.syncListCountSummary(label, count),
      itemBuilder: (ctx, group) {
        final item = ConflictListItem(
          group: group,
          onTap: () {
            ref.read(lastSettledConflictProvider.notifier).clear();
            beamToNamed(conflictDetailPath(group.id));
          },
        );
        if (!identical(group, _lastOpen)) return item;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            item,
            LayoutBuilder(
              builder: (context, constraints) => Padding(
                // In line with the text of the cards above.
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth >= conflictListWideBreakpoint
                      ? tokens.spacing.step6
                      : tokens.spacing.step5,
                  vertical: tokens.spacing.step4,
                ),
                child: Text(
                  ctx.messages.conflictListKept,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: colors.text.lowEmphasis,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
