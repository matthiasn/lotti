import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';

/// The owner of the month banners in the agent store. No agent stands behind
/// it: the app raises them itself.
const tunnelMonthAgentId = 'time_tunnel_month';

/// When the banner of [month] goes quiet by itself: seven days after the month
/// ended. Counted from the month, not from when the banner was raised, so a
/// device that is opened late does not bring it back on the others.
DateTime tunnelMonthQuietAt(DateTime month) =>
    DateTime(month.year, month.month + 1, 8);

/// One banner per month for all of the user's devices.
String tunnelMonthNudgeId(DateTime month) =>
    '$tunnelMonthAgentId:${tunnelMonthKey(month)}';

/// The month that ended last at [now].
DateTime tunnelLastMonth(DateTime now) => DateTime(now.year, now.month - 1);

/// Says once that a month is over and can be looked back on.
///
/// The banner is a nudge row, like the ones the evening plan raises, so the
/// shared dock shows it and its snooze and "not today" work on it unchanged.
class TunnelMonthBanners {
  new({
    required this._agents,
    required this._sync,
    required this._holdsMemories,
    required this._words,
    required this._onChanged,
  });

  final AgentRepository _agents;
  final AgentSyncService _sync;
  final Future<bool> Function(DateTime from, DateTime to) _holdsMemories;

  /// In the user's language when the banner is raised, since it is stored.
  final ({String headline, String cta}) Function(DateTime month) _words;
  final void Function() _onChanged;

  /// The banner of the month that ended last at [now], while it speaks. Raised
  /// when no device did so yet; null when that month holds nothing to look back
  /// on.
  Future<GoalNudgeEntity?> lastMonth(DateTime now) async {
    final month = tunnelLastMonth(now);
    final quietAt = tunnelMonthQuietAt(month);
    if (!now.isBefore(quietAt)) return null;
    final id = tunnelMonthNudgeId(month);
    final stored = await _agents.getEntity(id);
    // Whatever became of it: a month is announced once.
    if (stored is GoalNudgeEntity &&
        (stored.deletedAt != null || stored.status != NudgeStatus.active)) {
      return null;
    }
    // Also asked for a stored one: all it was raised for can be hidden by now,
    // as private entries are.
    if (!await _holdsMemories(month, DateTime(month.year, month.month + 1))) {
      return null;
    }
    if (stored is GoalNudgeEntity) return stored;
    final raisedAt = now.toUtc();
    final (:headline, :cta) = _words(month);
    final banner = AgentDomainEntity.goalNudge(
      id: id,
      agentId: tunnelMonthAgentId,
      status: NudgeStatus.active,
      brief: NudgeBrief(
        headline: headline,
        cta: cta,
        tone: NudgeTone.encourage,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: id,
      createdAt: raisedAt,
      updatedAt: raisedAt,
      vectorClock: null,
      staleAt: quietAt.toUtc(),
      activatedAt: raisedAt,
    ) as GoalNudgeEntity;
    await _sync.upsertEntity(banner);
    return banner;
  }

  /// Takes the banner of [month] down on every device: the user is there.
  ///
  /// Dismissed, not retired: that also wins over a device that raises the
  /// banner before it hears of this.
  Future<void> opened(DateTime month) async {
    final stored = await _agents.getEntity(tunnelMonthNudgeId(month));
    if (stored is! GoalNudgeEntity || stored.status != NudgeStatus.active) {
      return;
    }
    final now = clock.now().toUtc();
    await _sync.upsertEntity(
      stored.copyWith(
        status: NudgeStatus.dismissed,
        retiredAt: now,
        updatedAt: now,
      ),
    );
    _onChanged();
  }
}
