part of 'day_page.dart';

/// Hosts the three projections of the [DraftPlan] — Agenda (intent), Day
/// (mechanics) and Activity (what was said and recorded) — with a pill
/// toggle at the top.
///
/// Day is the default surface: the calendar-shaped "when does it happen"
/// projection, where planned blocks and the day's recorded time and events
/// sit on one time axis. Agenda ("what today is about") and Activity are a
/// tap away, and a pick survives day changes through
/// [dailyOsNextPlanViewProvider].
///
/// The day is planned in its planning chat ([DayPlannerChatPane]): a
/// conversation with the day's planner, beside the day on a wide window so
/// what it drafts or what the user accepts shows in the plan at once, and
/// over the page on a narrow one. With no plan ([hasPlan] false — the
/// route-level root passes a synthetic empty [draft]) the page still lands
/// on Day, so recorded sessions and events stay visible on the timeline.
class DayPage extends ConsumerStatefulWidget {
  const new({
    required this.draft,
    this.hasPlan = true,
    this.navigation,
    super.key,
  });

  final DraftPlan draft;

  /// False when [draft] is a synthetic empty aggregate for a day
  /// without a drafted plan.
  final bool hasPlan;

  /// Day navigation for the header's masthead and week strip. The
  /// route-level `DailyOsNextRoot` supplies it; without it the header leads
  /// with a back chevron instead.
  final DayNavigation? navigation;

  @override
  ConsumerState<DayPage> createState() => _DayPageState();
}

/// The day's footer: the way into its planning chat, and once there is a
/// plan the day's next step — "Looks good" or "Wrap up" — beside it. With
/// the chat open beside the day only the next step stays, and with nothing
/// to show the footer is gone. When Daily OS has no inference route the
/// chat would lead nowhere, so the footer is the one "Set up Daily OS"
/// action instead.
class _DayFooter extends StatelessWidget {
  const new({
    required this.draft,
    required this.hasPlan,
    required this.chatOpen,
    required this.onOpenChat,
    required this.onOpenSetup,
    required this.needsInferenceSetup,
    required this.onCommit,
    required this.onShutdown,
  });

  final DraftPlan draft;
  final bool hasPlan;

  /// Whether the chat is open beside the day.
  final bool chatOpen;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenSetup;
  final bool needsInferenceSetup;
  final VoidCallback onCommit;
  final VoidCallback onShutdown;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final children = <Widget>[
      if (needsInferenceSetup)
        DesignSystemButton(
          key: const Key('daily_os_day_setup_action'),
          label: messages.dailyOsSettingsSetupAction,
          leadingIcon: LottiIcons.settings,
          onPressed: onOpenSetup,
        )
      else if (!chatOpen)
        DesignSystemButton(
          key: const Key('daily_os_day_open_planner_chat'),
          label: messages.dailyOsPlannerChatOpen,
          leadingIcon: LottiIcons.chat,
          // The page's one filled button is the day's next step; without a
          // plan, talking to the planner is that step.
          variant: hasPlan
              ? DesignSystemButtonVariant.secondary
              : DesignSystemButtonVariant.primary,
          size: DesignSystemButtonSize.large,
          onPressed: onOpenChat,
        ),
      if (hasPlan && !needsInferenceSetup)
        _DayStageAction(
          draft: draft,
          onCommit: onCommit,
          onShutdown: onShutdown,
        ),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return DesignSystemGlassStrip(
      child: _OnPageColumn(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step5,
            vertical: tokens.spacing.step4,
          ),
          // Side by side where they fit; stacked on a narrow phone or at
          // large text, where two large buttons cannot share a row.
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: tokens.spacing.step3,
            overflowSpacing: tokens.spacing.step2,
            overflowAlignment: OverflowBarAlignment.end,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// The day's next step, beside the way into the chat: "Looks good" commits
/// a drafted day (with Undo on its toast); once committed, "Wrap up" opens
/// the shutdown. Either way it is the page's one filled button — the day's
/// next step is always its primary action.
class _DayStageAction extends StatelessWidget {
  const new({
    required this.draft,
    required this.onCommit,
    required this.onShutdown,
  });

  final DraftPlan draft;
  final VoidCallback onCommit;
  final VoidCallback onShutdown;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final drafted = draft.state == DayState.drafted;
    return DesignSystemButton(
      key: const Key('daily_os_day_stage_action'),
      label: drafted
          ? messages.dailyOsNextReviewLooksGood
          : messages.dailyOsNextDayWrapUpCta,
      size: DesignSystemButtonSize.large,
      onPressed: drafted ? onCommit : onShutdown,
    );
  }
}

/// Settings that need the user's attention — no inference route, or no
/// name to address them by — as one plain row in the nudge slot under the
/// header: a glyph and its words in `alert.warning` ink, and the action that
/// fixes it. No card of its own, so it does not compete with the briefing.
class _DailyOsSetupNudge extends StatelessWidget {
  const new({
    required this.status,
    required this.onOpenSettings,
  });

  final DailyOsSetupStatus status;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ink = tokens.colors.alert.warning.ink;
    final inferenceMissing = !status.hasInferenceRoute;
    return Padding(
      key: const Key('daily_os_setup_nudge'),
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
      child: Row(
        children: [
          Icon(
            inferenceMissing ? LottiIcons.warning : LottiIcons.personAdd,
            size: tokens.typography.size.subtitle2,
            color: ink,
          ),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inferenceMissing
                      ? messages.dailyOsSettingsSetupRequiredTitle
                      : messages.dailyOsSettingsNameNudgeTitle,
                  style: captionLabelStyle(tokens, color: ink),
                ),
                Text(
                  inferenceMissing
                      ? [
                          messages.dailyOsSettingsSetupRequiredBody,
                          if (!status.hasPreferredName)
                            messages.dailyOsSettingsNameNudgeBody,
                        ].join(' ')
                      : messages.dailyOsSettingsNameNudgeBody,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
          TextButton(
            onPressed: onOpenSettings,
            child: Text(
              inferenceMissing
                  ? messages.dailyOsSettingsSetupAction
                  : messages.dailyOsSettingsNameNudgeAction,
            ),
          ),
        ],
      ),
    );
  }
}

/// The day page's one reading column: the page's shared measure
/// ([kDetailContentMaxWidth]) from the left rail, so the briefing, the
/// agenda, the activity and the composer share a left edge and a width on
/// every tab instead of each finding its own. Non-binding on a phone.
class _OnPageColumn extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kDetailContentMaxWidth),
      child: child,
    ),
  );
}
