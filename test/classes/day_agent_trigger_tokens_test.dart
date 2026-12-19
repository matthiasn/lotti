import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/day_agent_trigger_tokens.dart';

void main() {
  group('token round-trips', () {
    test('dayAgentPlanningDayToken prefixes the day id', () {
      expect(
        dayAgentPlanningDayToken('dayplan-2026-05-25'),
        '${dayAgentPlanningDayPrefix}dayplan-2026-05-25',
      );
    });

    test('chat message tokens read back sorted, ignoring other tokens', () {
      expect(
        chatMessageIdsFromTriggerTokens({
          dayAgentChatMessageToken('m-2'),
          dayAgentPlanningDayToken('dayplan-2026-05-25'),
          dayAgentChatMessageToken('m-1'),
        }),
        ['m-1', 'm-2'],
      );
    });

    test('dayIdFromWorkspaceKey inverts dayAgentWorkspaceKey', () {
      const dayId = 'dayplan-2026-05-25';
      expect(dayIdFromWorkspaceKey(dayAgentWorkspaceKey(dayId)), dayId);
    });

    test('dayIdFromWorkspaceKey returns null for a non-day workspace', () {
      // The coordinator digest lane is deliberately not a `day:` partition, so
      // the record reaper must not read a day out of it.
      expect(dayIdFromWorkspaceKey(coordinatorDigestWorkspaceKey), isNull);
      expect(dayIdFromWorkspaceKey('day:'), isNull);
      expect(dayIdFromWorkspaceKey(''), isNull);
    });
  });

  group('resolvePlannerWakeDay', () {
    test('a retired drafting or refine token claims no day', () {
      final resolution = resolvePlannerWakeDay({
        'drafting:dayplan-2026-05-24',
        'refine:dayplan-2026-05-26',
        dayAgentPlanningDayToken('dayplan-2026-05-25'),
      });
      expect(resolution.dayId, 'dayplan-2026-05-25');
    });

    test('resolves the day from a digest token alone (ADR 0032)', () {
      final resolution = resolvePlannerWakeDay({
        dayAgentDigestToken('dayplan-2026-05-25'),
      });
      expect(resolution.dayId, 'dayplan-2026-05-25');
      expect(
        dayAgentDigestToken('dayplan-2026-05-25'),
        'digest:dayplan-2026-05-25',
      );
      // The digest lane is coordinator-scoped, never a day workspace, so a
      // digest can never coalesce with a day's plan work.
      expect(coordinatorDigestWorkspaceKey, 'coordinator:digest');
    });
  });

  group('token properties', () {
    List<String> kept(Iterable<String> ids) =>
        [for (final id in ids) id.trim()].where((id) => id.isNotEmpty).toList()
          ..sort();

    glados.Glados(
      glados.any.tokenFamilies,
      glados.ExploreConfig(numRuns: 400),
    ).test(
      'chat message ids read back trimmed and sorted, and nothing else',
      (families) {
        expect(
          chatMessageIdsFromTriggerTokens(families.tokens),
          kept(families.chatMessages),
        );
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.tokenFamilies,
      glados.ExploreConfig(numRuns: 400),
    ).test(
      'a wake resolves to a day only when its day tokens agree on one',
      (families) {
        final resolution = resolvePlannerWakeDay(families.tokens);
        final days = {
          ...kept([...families.planning, ...families.digest]),
        };

        expect(resolution.candidates, days);
        expect(resolution.isAmbiguous, days.length >= 2);
        expect(resolution.dayId, days.length == 1 ? days.single : null);
      },
      tags: 'glados',
    );

    glados.Glados2(
      glados.any.nonEmptyLetterOrDigits,
      glados.any.letterOrDigits,
    ).test(
      'a day workspace key gives its day back; any other key gives none',
      (dayId, other) {
        expect(dayIdFromWorkspaceKey(dayAgentWorkspaceKey(dayId)), dayId);
        expect(dayIdFromWorkspaceKey('x$other'), isNull);
        expect(dayIdFromWorkspaceKey(coordinatorDigestWorkspaceKey), isNull);
      },
      tags: 'glados',
    );
  });
}

class _TokenFamilies {
  const new({
    required this.chatMessages,
    required this.planning,
    required this.digest,
  });

  final List<String> chatMessages;
  final List<String> planning;
  final List<String> digest;

  Set<String> get tokens => {
    ...chatMessages.map(dayAgentChatMessageToken),
    ...planning.map(dayAgentPlanningDayToken),
    ...digest.map(dayAgentDigestToken),
    // Unrelated vocabulary riding on the same wake.
    'goal-cadence',
    'goal-escalation:2026-W32',
    coordinatorDigestWorkspaceKey,
  };

  @override
  String toString() =>
      '_TokenFamilies(chatMessages: $chatMessages, planning: $planning, '
      'digest: $digest)';
}

extension _AnyTokenFamilies on glados.Any {
  /// Distinct raw ids per family; they may be blank, padded or contain a
  /// colon, as ids from an older peer might.
  glados.Generator<List<String>> get _ids =>
      glados.ListAnys(this)
          .listWithLengthInRange(
            0,
            5,
            glados.AnyUtils(this).choose(const [
              'dayplan-2026-08-08',
              'dayplan-2026-08-09',
              'a',
              ' a',
              'a ',
              'b1',
              'a:b',
              '',
              ' ',
            ]),
          )
          .map((ids) => ids.toSet().toList());

  glados.Generator<_TokenFamilies> get tokenFamilies =>
      glados.CombinableAny(this).combine3(
        _ids,
        _ids,
        _ids,
        (
          List<String> chatMessages,
          List<String> planning,
          List<String> digest,
        ) => _TokenFamilies(
          chatMessages: chatMessages,
          planning: planning,
          digest: digest,
        ),
      );
}
