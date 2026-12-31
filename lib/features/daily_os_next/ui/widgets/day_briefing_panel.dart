import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:material_ui/material_ui.dart';

/// How old a briefing gets before it says when it was written.
const _outdatedAfter = Duration(hours: 1);

/// The button that unfolds the day briefing at the top of the Agenda, on
/// every day and at every hour.
class DayBriefingButton extends ConsumerWidget {
  const new({required this.draft, super.key});

  final DraftPlan draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = dayBriefingControllerProvider(draft.dayDate);
    final open = ref.watch(provider.select((state) => state.open));
    final focusTaskId = watchDayFocusTaskId(ref.watch, draft.dayDate);
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: DesignSystemButton(
          key: const ValueKey('day_briefing_button'),
          label: context.messages.dailyOsBriefingOpen,
          trailingIcon: open ? LottiIcons.chevronUp : LottiIcons.chevronDown,
          variant: DesignSystemButtonVariant.quiet,
          alignsLabelToLeadingEdge: true,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: () => ref
              .read(provider.notifier)
              .toggle(
                draft: draft,
                languageCode: Localizations.localeOf(context).languageCode,
                focusTaskId: focusTaskId,
              ),
        ),
      ),
    );
  }
}

/// The day briefing, unfolded on the page: the planner's few sentences on
/// what the lists below cannot say, and nothing they do say.
///
/// An hour after it was written it says so.
class DayBriefingPanel extends ConsumerStatefulWidget {
  const new({
    required this.draft,
    super.key,
  });

  final DraftPlan draft;

  @override
  ConsumerState<DayBriefingPanel> createState() => _DayBriefingPanelState();
}

class _DayBriefingPanelState extends ConsumerState<DayBriefingPanel> {
  /// What is offered depends on the minute.
  late final Timer _minute;

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _minute.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final draft = widget.draft;
    final day = draft.dayDate;
    final now = clock.now();
    final state = ref.watch(dayBriefingControllerProvider(day));
    final read = ref.watch(dayBriefingProvider(day));
    // Written while private entries showed: hidden with them.
    final showsPrivate =
        ref.watch(configFlagProvider(privateFlag)).value ?? false;
    final hidden = (read.value?.data.mayNamePrivate ?? false) && !showsPrivate;
    final briefing = hidden ? null : read.value;
    final focusTaskId = watchDayFocusTaskId(ref.watch, day);

    final meta = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final awaited =
        briefing == null &&
        (state.writing || (!read.hasValue && !read.hasError));

    final update = DesignSystemButton(
      alignsLabelToLeadingEdge: true,
      key: const ValueKey('day_briefing_update'),
      label: messages.agentCardUpdate,
      leadingIcon: LottiIcons.refresh,
      variant: DesignSystemButtonVariant.quiet,
      tapTargetSize: MaterialTapTargetSize.padded,
      isLoading: state.writing,
      onPressed: () => ref
          .read(dayBriefingControllerProvider(day).notifier)
          .write(
            draft: draft,
            languageCode: Localizations.localeOf(context).languageCode,
            focusTaskId: focusTaskId,
          ),
    );
    final failure = switch (state.error ??
        (read.hasValue || state.writing ? null : read.error)) {
      null => null,
      DayBriefingNoModelException() => messages.dailyOsBriefingNoModel,
      // The model answered, but without a briefing: no internal words shown.
      DayBriefingException() => messages.dailyOsBriefingUnreadable,
      final error => messages.dailyOsBriefingFailed('$error'),
    };
    final outdated = briefing != null && _outdated(briefing, day, now);

    final body = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (outdated)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.step2),
            child: Text(
              messages.dailyOsBriefingOutdated(
                _writtenAt(context, briefing, day),
              ),
              key: const ValueKey('day_briefing_outdated'),
              style: meta,
            ),
          ),
        if (briefing != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: TldrBody.maxReadingWidth,
              ),
              child: Text(
                briefing.data.lead,
                key: const ValueKey('day_briefing_lead'),
                style: body,
              ),
            ),
          )
        else if (awaited)
          _Writing(label: messages.dailyOsBriefingWriting)
        else if (failure == null)
          Text(
            hidden
                ? messages.dailyOsBriefingIntro
                : messages.dailyOsBriefingEmpty,
            key: const ValueKey('day_briefing_hint'),
            style: meta,
          ),
        if (failure != null)
          Padding(
            padding: EdgeInsets.only(
              top: briefing == null ? 0 : tokens.spacing.step3,
            ),
            child: Text(
              failure,
              key: const ValueKey('day_briefing_failure'),
              style: meta.copyWith(color: tokens.colors.alert.error.ink),
            ),
          ),
        SizedBox(height: tokens.spacing.step3),
        _footer(
          context,
          update: update,
          spoken: briefing?.data.lead ?? '',
        ),
      ],
    );
  }

  Widget _footer(
    BuildContext context, {
    required Widget update,
    required String spoken,
  }) {
    final messages = context.messages;
    final voice = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: dailyOsPlannerAgentId,
      taskId: null,
    );
    return Row(
      children: [
        update,
        const Spacer(),
        if (spoken.isNotEmpty && SummaryReadAloudButton.canSpeak(ref, voice))
          SummaryReadAloudButton(
            sourceId: DayBriefingController.speechSourceIdFor(
              widget.draft.dayDate,
            ),
            text: spoken,
            cloudRoute: voice,
            playLabel: messages.dailyOsBriefingReadAloud,
          ),
      ],
    );
  }

  /// Whether the day went on for [_outdatedAfter] since [briefing].
  static bool _outdated(
    DayBriefingEntity briefing,
    DateTime day,
    DateTime now,
  ) {
    final end = DateTime(day.year, day.month, day.day + 1);
    final until = now.isAfter(end) ? end : now;
    return !now.isBefore(day) &&
        until.difference(briefing.updatedAt) >= _outdatedAfter;
  }

  /// When [briefing] was written: the time, with the date when that was not
  /// on the day itself.
  static String _writtenAt(
    BuildContext context,
    DayBriefingEntity briefing,
    DateTime day,
  ) {
    final at = briefing.updatedAt.toLocal();
    return DateUtils.isSameDay(at, day)
        ? formatClock(context, at)
        : deviceTimestampLabel(context, at);
  }
}

/// Holds the place of the words while the first briefing is written.
class _Writing extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    Widget line(double share) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share,
      child: DesignSystemSkeleton(height: tokens.spacing.step4),
    );
    return Semantics(
      label: label,
      liveRegion: true,
      child: Column(
        key: const ValueKey('day_briefing_writing'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [line(1), line(1), line(0.6)],
      ),
    );
  }
}
