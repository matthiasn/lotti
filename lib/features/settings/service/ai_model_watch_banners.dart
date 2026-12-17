import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';

/// The owner of the new-model banners in the agent store. No agent stands
/// behind it: the app raises these banners itself.
const aiModelWatchAgentId = 'ai_model_watch';

/// Provenance key naming the provider a banner is about.
const aiModelWatchProviderKey = 'aiModelWatchProvider';

/// Provenance key naming the device that raised a banner.
const aiModelWatchHostKey = 'aiModelWatchHost';

/// How long a banner speaks before it goes quiet by itself. The models stay
/// marked as new in AI settings until they are marked as seen there.
const aiModelWatchBannerLifetime = Duration(days: 7);

/// Id of the banner [host] raises for [providerId]. One per device and
/// provider: what is new is each device's own finding, so a device reads and
/// writes only its own banners and two devices never rewrite each other's.
String aiModelWatchNudgeId(String host, String providerId) =>
    'ai_model_watch_nudge:$host:$providerId';

/// One provider with models the user has not seen, and the words to say so —
/// in the user's language at the time of writing, since the banner is stored.
typedef AiModelWatchAnnouncement = ({
  String providerId,
  List<String> modelIds,
  String headline,
  String tagline,
  String cta,
});

/// Keeps this device's new-model banners in line with what is new: one
/// active banner per provider with unseen models, none for the others.
///
/// The banners are nudge rows, like the ones the evening plan raises, so the
/// shared dock shows them and its snooze, "not today" and rating work on
/// them unchanged.
class AiModelWatchBanners {
  new({
    required this._repository,
    required this._syncService,
  });

  final AgentRepository _repository;
  final AgentSyncService _syncService;
  Future<void> _tail = Future<void>.value();

  /// Raises a banner for each of [announcements], takes down this device's
  /// banners for every other provider, and returns this device's banners as
  /// they are stored afterwards, whatever their state.
  ///
  /// A banner is raised anew only when its provider's set of unseen models
  /// changed, or when it had been taken down: the same set again leaves a
  /// snoozed, dismissed or faded banner as it is. A new activation is shown
  /// again at once.
  ///
  /// Calls run one after another, each reading what the one before stored:
  /// two that overlapped would both work from the same rows, and the later
  /// could take down an older picture of a banner the earlier just raised.
  Future<List<GoalNudgeEntity>> reconcile(
    List<AiModelWatchAnnouncement> announcements,
  ) {
    final result = _tail.then((_) => _reconcile(announcements));
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<List<GoalNudgeEntity>> _reconcile(
    List<AiModelWatchAnnouncement> announcements,
  ) async {
    final host = await _syncService.localHost();
    final stored = {for (final row in await _ownRows(host)) row.id: row};
    final announced = <String>{};
    final now = clock.now().toUtc();
    var changed = false;
    for (final announcement in announcements) {
      final id = aiModelWatchNudgeId(host, announcement.providerId);
      announced.add(id);
      final row = stored[id];
      final digest = sha1
          .convert(
            utf8.encode(
              jsonEncode([
                announcement.providerId,
                [...announcement.modelIds]..sort(),
              ]),
            ),
          )
          .toString();
      if (row != null &&
          row.briefDigest == digest &&
          row.status != NudgeStatus.retired) {
        continue;
      }
      final brief = NudgeBrief(
        headline: announcement.headline,
        tagline: announcement.tagline,
        cta: announcement.cta,
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      );
      final staleAt = now.add(aiModelWatchBannerLifetime);
      // Written whole on every activation: a snooze or "not today" also
      // leaves a quiet deadline in the provenance for older clients, and
      // carrying it over would keep the new activation hidden until then.
      final provenance = {
        aiModelWatchProviderKey: announcement.providerId,
        aiModelWatchHostKey: host,
      };
      await _syncService.upsertEntity(
        row == null
            ? AgentDomainEntity.goalNudge(
                id: id,
                agentId: aiModelWatchAgentId,
                status: NudgeStatus.active,
                brief: brief,
                briefDigest: digest,
                createdAt: now,
                updatedAt: now,
                vectorClock: null,
                staleAt: staleAt,
                activatedAt: now,
                provenance: provenance,
              )
            : row.copyWith(
                status: NudgeStatus.active,
                brief: brief,
                briefDigest: digest,
                updatedAt: now,
                staleAt: staleAt,
                activatedAt: now,
                retiredAt: null,
                snoozedUntil: null,
                dismissedForDayAt: null,
                activationCount: row.activationCount + 1,
                provenance: provenance,
              ),
      );
      changed = true;
    }
    for (final row in stored.values) {
      if (row.status != NudgeStatus.active || announced.contains(row.id)) {
        continue;
      }
      await _syncService.upsertEntity(
        row.copyWith(
          status: NudgeStatus.retired,
          retiredAt: now,
          updatedAt: now,
        ),
      );
      changed = true;
    }
    return changed ? _ownRows(host) : stored.values.toList();
  }

  /// The banners [host] raised, whatever their state.
  Future<List<GoalNudgeEntity>> _ownRows(String host) async => [
    for (final entity in await _repository.getEntitiesByAgentId(
      aiModelWatchAgentId,
      type: AgentEntityTypes.goalNudge,
    ))
      if (entity is GoalNudgeEntity &&
          entity.deletedAt == null &&
          entity.provenance[aiModelWatchHostKey] == host &&
          entity.provenance.containsKey(aiModelWatchProviderKey))
        entity,
  ];
}
