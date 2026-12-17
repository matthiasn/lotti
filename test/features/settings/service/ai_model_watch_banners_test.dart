import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/settings/service/ai_model_watch_banners.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

/// Quiets a banner the way the dock does.
typedef _Quiet = AgentDomainEntity Function(NudgeEntityView nudge, DateTime at);

/// The host `MockAgentSyncService` answers as.
const _host = 'test-host';

final _raisedAt = DateTime.utc(2024, 3, 15, 9);

AiModelWatchAnnouncement _announcement(
  String providerId,
  List<String> modelIds, {
  String headline = 'Mistral has new models',
}) => (
  providerId: providerId,
  modelIds: modelIds,
  headline: headline,
  tagline: modelIds.join(', '),
  cta: 'Review models',
);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late AiModelWatchBanners banners;

  /// The agent store's rows under the new-model owner, by id.
  late Map<String, AgentDomainEntity> rows;
  late List<AgentDomainEntity> written;
  late DateTime now;

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    rows = {};
    written = [];
    now = _raisedAt;
    when(
      () => repository.getEntitiesByAgentId(
        aiModelWatchAgentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => rows.values.toList());
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      written.add(entity);
      rows[entity.id] = entity;
    });
    banners = AiModelWatchBanners(
      repository: repository,
      syncService: syncService,
    );
  });

  Future<List<GoalNudgeEntity>> reconcile(
    List<AiModelWatchAnnouncement> announcements,
  ) => withClock(Clock.fixed(now), () => banners.reconcile(announcements));

  GoalNudgeEntity row(String providerId, {String host = _host}) =>
      rows[aiModelWatchNudgeId(host, providerId)]! as GoalNudgeEntity;

  group('raising', () {
    test('a provider with unseen models gets one active banner of this '
        "device, with the announcement's words and a week to live", () async {
      final result = await reconcile([
        _announcement('mistral', ['flash', 'large']),
      ]);

      final banner = row('mistral');
      expect(result, [banner]);
      expect(banner.id, 'ai_model_watch_nudge:test-host:mistral');
      expect(banner.agentId, aiModelWatchAgentId);
      expect(banner.status, NudgeStatus.active);
      expect(banner.brief.headline, 'Mistral has new models');
      expect(banner.brief.tagline, 'flash, large');
      expect(banner.brief.cta, 'Review models');
      expect(banner.activatedAt, _raisedAt);
      expect(banner.staleAt, _raisedAt.add(aiModelWatchBannerLifetime));
      expect(banner.activationCount, 1);
      expect(banner.provenance, {
        aiModelWatchProviderKey: 'mistral',
        aiModelWatchHostKey: _host,
      });
    });

    test('each announced provider gets its own banner', () async {
      final result = await reconcile([
        _announcement('mistral', ['flash']),
        _announcement('gemini', ['pro']),
      ]);

      expect(result.map((banner) => banner.id), {
        aiModelWatchNudgeId(_host, 'mistral'),
        aiModelWatchNudgeId(_host, 'gemini'),
      });
    });

    test('the same unseen models again write nothing — in another order or '
        'another language too', () async {
      await reconcile([
        _announcement('mistral', ['flash', 'large']),
      ]);
      written.clear();

      final result = await reconcile([
        _announcement(
          'mistral',
          ['large', 'flash'],
          headline: 'Mistral hat neue Modelle',
        ),
      ]);

      expect(written, isEmpty);
      expect(result.single.brief.headline, 'Mistral has new models');
    });

    test('one more unseen model raises the same banner anew: next '
        'activation, shown again, a fresh week', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      final first = row('mistral');
      rows[first.id] = first.copyWith(
        snoozedUntil: _raisedAt.add(const Duration(hours: 8)),
        dismissedForDayAt: _raisedAt,
      );
      now = _raisedAt.add(const Duration(hours: 3));

      await reconcile([
        _announcement('mistral', ['flash', 'pixtral'], headline: 'Two now'),
      ]);

      final again = row('mistral');
      expect(again.activationCount, 2);
      expect(again.brief.headline, 'Two now');
      expect(again.activatedAt, now);
      expect(again.staleAt, now.add(aiModelWatchBannerLifetime));
      expect(again.snoozedUntil, isNull);
      expect(again.dismissedForDayAt, isNull);
      expect(again.createdAt, _raisedAt, reason: 'the same row, not a new one');
    });

    test('a banner that was taken down is raised again for the same models: '
        'a new watch found them anew', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      await reconcile([]);
      expect(row('mistral').status, NudgeStatus.retired);
      now = _raisedAt.add(const Duration(days: 2));

      await reconcile([
        _announcement('mistral', ['flash']),
      ]);

      final again = row('mistral');
      expect(again.status, NudgeStatus.active);
      expect(again.retiredAt, isNull);
      expect(again.activationCount, 2);
      expect(again.activatedAt, now);
    });

    test('calls that overlap run one after another: the later one takes down '
        'the banner as the earlier one left it', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      written.clear();

      final raising = reconcile([
        _announcement('mistral', ['flash', 'pixtral']),
      ]);
      final takingDown = reconcile([]);
      await Future.wait([raising, takingDown]);

      expect(written.map((row) => (row as GoalNudgeEntity).status), [
        NudgeStatus.active,
        NudgeStatus.retired,
      ]);
      expect(
        (written.last as GoalNudgeEntity).activationCount,
        2,
        reason: 'retired from the raised row, not from an older picture of it',
      );
      expect(row('mistral').status, NudgeStatus.retired);
    });

    test('a call that fails does not hold up the next', () async {
      var fail = true;
      when(
        () => repository.getEntitiesByAgentId(
          aiModelWatchAgentId,
          type: AgentEntityTypes.goalNudge,
        ),
      ).thenAnswer((_) async {
        if (fail) throw StateError('db closed');
        return rows.values.toList();
      });

      await expectLater(
        reconcile([
          _announcement('mistral', ['flash']),
        ]),
        throwsStateError,
      );
      fail = false;
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);

      expect(row('mistral').status, NudgeStatus.active);
    });

    for (final (quieted, quiet) in <(String, _Quiet)>[
      (
        'snoozed',
        (nudge, at) => snoozeNudgeBannerEntity(
          nudge: nudge,
          now: at,
          until: at.add(const Duration(hours: 8)),
          eventId: 'snooze-1',
        ),
      ),
      (
        'dismissed for the day',
        (nudge, at) => dismissNudgeBannerForDayEntity(
          nudge: nudge,
          now: at,
          eventId: 'dismissal-1',
        ),
      ),
    ]) {
      test(
        'a banner $quieted through the dock speaks again at once when '
        'one more model appears — no quiet deadline is carried over',
        () async {
          await reconcile([
            _announcement('mistral', ['flash']),
          ]);
          final first = row('mistral');
          final quietedRow = quiet(NudgeEntityView.of(first)!, _raisedAt);
          rows[first.id] = quietedRow;
          now = _raisedAt.add(const Duration(hours: 1));
          expect(
            nudgeBannerIsSnoozed(NudgeEntityView.of(quietedRow)!, now) ||
                nudgeBannerIsDismissedForDay(
                  NudgeEntityView.of(quietedRow)!,
                  now,
                ),
            isTrue,
            reason: 'the banner is quiet before the new model appears',
          );

          await reconcile([
            _announcement('mistral', ['flash', 'pixtral']),
          ]);

          final again = NudgeEntityView.of(row('mistral'))!;
          expect(nudgeBannerSnoozedUntil(again), isNull);
          expect(nudgeBannerIsSnoozed(again, now), isFalse);
          expect(nudgeBannerIsDismissedForDay(again, now), isFalse);
          expect(row('mistral').provenance, {
            aiModelWatchProviderKey: 'mistral',
            aiModelWatchHostKey: _host,
          });
        },
      );
    }
  });

  group('taking down', () {
    test(
      'a provider that is no longer announced has its banner retired',
      () async {
        await reconcile([
          _announcement('mistral', ['flash']),
          _announcement('gemini', ['pro']),
        ]);
        now = _raisedAt.add(const Duration(hours: 1));

        final result = await reconcile([
          _announcement('gemini', ['pro']),
        ]);

        expect(row('mistral').status, NudgeStatus.retired);
        expect(row('mistral').retiredAt, now);
        expect(row('gemini').status, NudgeStatus.active);
        expect(
          result,
          hasLength(2),
          reason: 'a retired banner is still stored',
        );
      },
    );

    test('a retired banner is not retired a second time', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      await reconcile(const []);
      written.clear();

      await reconcile(const []);

      expect(written, isEmpty);
    });

    test('a retired banner comes back active when its provider has other '
        'unseen models', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      await reconcile(const []);

      await reconcile([
        _announcement('mistral', ['pixtral']),
      ]);

      expect(row('mistral').status, NudgeStatus.active);
      expect(row('mistral').retiredAt, isNull);
      expect(row('mistral').activationCount, 2);
    });
  });

  group("rows that are not this device's banners", () {
    test("another device's banner is neither returned nor retired, and "
        "does not stand in for this device's own", () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      final own = row('mistral');
      final foreign = own.copyWith(
        id: aiModelWatchNudgeId('other-host', 'mistral'),
        provenance: {
          aiModelWatchProviderKey: 'mistral',
          aiModelWatchHostKey: 'other-host',
        },
      );
      rows
        ..clear()
        ..[foreign.id] = foreign;
      written.clear();

      final afterNothingNew = await reconcile(const []);
      expect(afterNothingNew, isEmpty);
      expect(written, isEmpty);

      final afterOwnNews = await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      expect(afterOwnNews.single.id, aiModelWatchNudgeId(_host, 'mistral'));
      expect(row('mistral', host: 'other-host'), foreign);
    });

    test('deleted rows, rows naming no provider and rows of another kind '
        'are left alone', () async {
      await reconcile([
        _announcement('mistral', ['flash']),
      ]);
      final banner = row('mistral');
      rows
        ..clear()
        ..['deleted'] = banner.copyWith(
          id: 'deleted',
          deletedAt: _raisedAt,
        )
        ..['no-provider'] = banner.copyWith(
          id: 'no-provider',
          provenance: {aiModelWatchHostKey: _host},
        )
        ..['other-kind'] = AgentDomainEntity.relationshipNudge(
          id: 'other-kind',
          agentId: aiModelWatchAgentId,
          status: NudgeStatus.active,
          brief: banner.brief,
          briefDigest: 'x',
          createdAt: _raisedAt,
          updatedAt: _raisedAt,
          vectorClock: null,
        );
      written.clear();

      final result = await reconcile(const []);

      expect(result, isEmpty);
      expect(written, isEmpty);
    });
  });
}
