import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/time_tunnel/service/tunnel_month_banners.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late Map<String, AgentDomainEntity> rows;
  late List<AgentDomainEntity> written;
  late List<(DateTime, DateTime)> asked;
  late bool holds;
  late int changes;
  late TunnelMonthBanners banners;

  setUp(() {
    rows = {};
    written = [];
    asked = [];
    holds = true;
    changes = 0;
    final agents = MockAgentRepository();
    when(() => agents.getEntity(any())).thenAnswer(
      (it) async => rows[it.positionalArguments.single],
    );
    final sync = MockAgentSyncService();
    when(() => sync.upsertEntity(any())).thenAnswer((it) async {
      final entity = it.positionalArguments.single as AgentDomainEntity;
      written.add(entity);
      rows[entity.id] = entity;
    });
    banners = TunnelMonthBanners(
      agents: agents,
      sync: sync,
      holdsMemories: (from, to) async {
        asked.add((from, to));
        return holds;
      },
      words: (month) => (headline: 'Month ${month.month}', cta: 'Look'),
      onChanged: () => changes++,
    );
  });

  Future<GoalNudgeEntity?> on(DateTime now) =>
      withClock(Clock.fixed(now), banners.lastMonth);

  test('a month that is over is announced once, for a week', () async {
    final banner = (await on(DateTime(2026, 12, 1, 9)))!;
    expect(banner.id, 'time_tunnel_month:2026-11');
    expect(banner.agentId, tunnelMonthAgentId);
    expect(banner.status, NudgeStatus.active);
    expect(banner.brief.headline, 'Month 11');
    expect(banner.brief.cta, 'Look');
    expect(banner.staleAt, DateTime(2026, 12, 8, 9).toUtc());
    // November, to the last second of it.
    expect(asked, [(DateTime(2026, 11), DateTime(2026, 12))]);

    // Later in the month the stored one stands, whatever became of it.
    expect(await on(DateTime(2026, 12, 20)), banner);
    expect(written, hasLength(1));

    final next = await on(DateTime(2027, 1, 3));
    expect(next!.id, 'time_tunnel_month:2026-12');
  });

  test('a month with nothing to look back on is not announced, until it has '
      'something', () async {
    holds = false;
    expect(await on(DateTime(2026, 12)), isNull);
    expect(written, isEmpty);
    // What another device recorded has arrived.
    holds = true;
    expect(await on(DateTime(2026, 12, 2)), isNotNull);
  });

  test(
    'is taken down once the user is there, and does not come back',
    () async {
      await on(DateTime(2026, 12));
      await banners.opened(DateTime(2026, 11));
      expect(
        (rows.values.single as GoalNudgeEntity).status,
        NudgeStatus.dismissed,
      );
      expect(changes, 1);
      expect((await on(DateTime(2026, 12, 2)))!.status, NudgeStatus.dismissed);

      // Opening it again, or a month that was never announced, writes nothing.
      await banners.opened(DateTime(2026, 11));
      await banners.opened(DateTime(2026, 5));
      expect(written, hasLength(2));
      expect(changes, 1);
    },
  );

  test(
    'stays down when another device raises it before it hears of that',
    () async {
      final raised = (await on(DateTime(2026, 12)))!;
      await banners.opened(DateTime(2026, 11));
      final opened = rows.values.single as GoalNudgeEntity;
      expect(
        resolveConcurrentAgentEntityOverride(local: raised, incoming: opened),
        ConcurrentWinner.incoming,
      );
      expect(
        resolveConcurrentAgentEntityOverride(local: opened, incoming: raised),
        ConcurrentWinner.local,
      );
    },
  );

  test('January looks back on December', () {
    expect(tunnelLastMonth(DateTime(2027, 1, 15)), DateTime(2026, 12));
  });
}
