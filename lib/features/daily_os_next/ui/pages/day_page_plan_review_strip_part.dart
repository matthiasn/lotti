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

/// The day's footer: the way into its planning chat, gone while the chat is
/// open beside the day. When Daily OS has no inference route the chat would
/// lead nowhere, so the footer is the one "Set up Daily OS" action instead.
class _DayFooter extends StatelessWidget {
  const new({
    required this.chatOpen,
    required this.onOpenChat,
    required this.onOpenSetup,
    required this.needsInferenceSetup,
  });

  /// Whether the chat is open beside the day.
  final bool chatOpen;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenSetup;
  final bool needsInferenceSetup;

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
          size: DesignSystemButtonSize.large,
          onPressed: onOpenChat,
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
    final messages = context.messages;
    final inferenceMissing = !status.hasInferenceRoute;
    return _NudgeRow(
      key: const Key('daily_os_setup_nudge'),
      icon: inferenceMissing ? LottiIcons.warning : LottiIcons.personAdd,
      title: inferenceMissing
          ? messages.dailyOsSettingsSetupRequiredTitle
          : messages.dailyOsSettingsNameNudgeTitle,
      body: inferenceMissing
          ? [
              messages.dailyOsSettingsSetupRequiredBody,
              if (!status.hasPreferredName)
                messages.dailyOsSettingsNameNudgeBody,
            ].join(' ')
          : messages.dailyOsSettingsNameNudgeBody,
      action: inferenceMissing
          ? messages.dailyOsSettingsSetupAction
          : messages.dailyOsSettingsNameNudgeAction,
      onAction: onOpenSettings,
    );
  }
}

/// One plain row in the nudge slot: a glyph and its words in
/// `alert.warning` ink, and the action that settles it.
class _NudgeRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
    this.body,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ink = tokens.colors.alert.warning.ink;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
      child: Row(
        children: [
          Icon(icon, size: tokens.typography.size.subtitle2, color: ink),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: captionLabelStyle(tokens, color: ink)),
                if (body case final body?)
                  Text(
                    body,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
          TextButton(onPressed: onAction, child: Text(action)),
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
