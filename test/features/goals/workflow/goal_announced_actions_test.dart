import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_announced_actions.dart';

void main() {
  final offered = {...goalAnnounceableToolNames};

  group('goalUnmadeAnnouncedActions', () {
    test('names the announced tools not made, in the order announced', () {
      expect(
        goalUnmadeAnnouncedActions(
          announced: [
            GoalAgentToolNames.rememberGoalFact,
            GoalAgentToolNames.recordGoalObservation,
            GoalAgentToolNames.proposeGoalRevision,
          ],
          made: {GoalAgentToolNames.recordGoalObservation},
          offered: offered,
        ),
        [
          GoalAgentToolNames.rememberGoalFact,
          GoalAgentToolNames.proposeGoalRevision,
        ],
      );
    });

    test(
      'a banner is kept by a create or a rerun, whichever was announced',
      () {
        expect(
          goalUnmadeAnnouncedActions(
            announced: [GoalAgentToolNames.createGoalAd],
            made: {GoalAgentToolNames.rerunGoalAd},
            offered: offered,
          ),
          isEmpty,
        );
        expect(
          goalUnmadeAnnouncedActions(
            announced: [GoalAgentToolNames.rerunGoalAd],
            made: {GoalAgentToolNames.createGoalAd},
            offered: offered,
          ),
          isEmpty,
        );
      },
    );

    test('leaves out tools the wake withheld, the reply itself, unknown '
        'names, non-strings and repeats', () {
      expect(
        goalUnmadeAnnouncedActions(
          announced: [
            GoalAgentToolNames.createGoalAd,
            GoalAgentToolNames.replyToUser,
            GoalAgentToolNames.searchGoalMemory,
            'delete_everything',
            42,
            GoalAgentToolNames.rememberGoalFact,
            GoalAgentToolNames.rememberGoalFact,
          ],
          made: const {},
          offered: {...offered}..remove(GoalAgentToolNames.createGoalAd),
        ),
        [GoalAgentToolNames.rememberGoalFact],
      );
    });

    test('anything but a list announces nothing', () {
      for (final announced in [
        null,
        'remember_goal_fact',
        {'a': 1},
      ]) {
        expect(
          goalUnmadeAnnouncedActions(
            announced: announced,
            made: const {},
            offered: offered,
          ),
          isEmpty,
        );
      }
    });
  });

  test('the prompt names the missing calls and forbids a second reply', () {
    final one = goalAnnouncedActionsPrompt([
      GoalAgentToolNames.rememberGoalFact,
    ]);
    expect(one, contains('remember_goal_fact'));
    expect(one, contains('that call'));
    expect(one, contains('Do not call reply_to_user again.'));

    final two = goalAnnouncedActionsPrompt([
      GoalAgentToolNames.rememberGoalFact,
      GoalAgentToolNames.proposeGoalRevision,
    ]);
    expect(two, contains('remember_goal_fact, propose_goal_revision_v2'));
    expect(two, contains('those calls'));
  });

  group('GoalAnnouncedActions', () {
    test('asks for the missing calls once a wake', () {
      final actions = GoalAnnouncedActions()
        ..announced = [GoalAgentToolNames.rememberGoalFact];

      expect(
        actions.continuationPrompt(),
        goalAnnouncedActionsPrompt([GoalAgentToolNames.rememberGoalFact]),
      );
      expect(actions.continuationPrompt(), isNull);
    });

    test('asks nothing once the announced call is made', () {
      final actions = GoalAnnouncedActions()
        ..announced = [GoalAgentToolNames.rememberGoalFact]
        ..made(GoalAgentToolNames.rememberGoalFact);

      expect(actions.continuationPrompt(), isNull);
    });

    test('asks nothing before a reply announces anything, and still asks '
        'when one does later in the wake', () {
      final actions = GoalAnnouncedActions();
      expect(actions.continuationPrompt(), isNull);

      actions.announced = [GoalAgentToolNames.rememberGoalFact];
      expect(actions.continuationPrompt(), isNotNull);
    });

    test('adds the request to a turn the wake takes anyway, once', () {
      final actions = GoalAnnouncedActions()
        ..announced = [GoalAgentToolNames.rememberGoalFact];

      expect(
        actions.withContinuationPrompt('Read what you recalled.'),
        'Read what you recalled.\n\n'
        '${goalAnnouncedActionsPrompt([GoalAgentToolNames.rememberGoalFact])}',
      );
      expect(
        actions.withContinuationPrompt('Read what you recalled.'),
        'Read what you recalled.',
      );
    });

    test('asks once for a corrected reply when it claimed what the wake '
        'could not do', () {
      final actions = GoalAnnouncedActions()
        ..offered = {GoalAgentToolNames.replyToUser}
        ..announced = [GoalAgentToolNames.proposeGoalNextStep];

      expect(
        actions.continuationPrompt(),
        goalCorrectReplyPrompt([GoalAgentToolNames.proposeGoalNextStep]),
      );
      expect(actions.correctingReply, isTrue);
      expect(actions.continuationPrompt(), isNull);
    });

    test('asks for a missing call and a corrected reply in one turn', () {
      final actions = GoalAnnouncedActions()
        ..offered = {
          GoalAgentToolNames.replyToUser,
          GoalAgentToolNames.rememberGoalFact,
        }
        ..announced = [
          GoalAgentToolNames.rememberGoalFact,
          GoalAgentToolNames.proposeGoalNextStep,
        ];

      final prompt = actions.continuationPrompt();
      expect(prompt, contains('Make these calls now: remember_goal_fact.'));
      expect(
        prompt,
        endsWith(
          goalCorrectReplyPrompt([GoalAgentToolNames.proposeGoalNextStep]),
        ),
      );
    });

    test('asks nothing on the forced retries, which offer no tools', () {
      final actions = GoalAnnouncedActions()
        ..offered = const {}
        ..announced = [GoalAgentToolNames.proposeGoalNextStep];

      expect(actions.continuationPrompt(), isNull);
    });

    test('asks nothing for a banner tool the wake did not offer', () {
      final actions = GoalAnnouncedActions()
        ..offered = {GoalAgentToolNames.replyToUser}
        ..announced = [GoalAgentToolNames.createGoalAd];

      expect(actions.continuationPrompt(), isNull);
    });
  });
}
