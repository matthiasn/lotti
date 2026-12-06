import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The planned day at a glance: its working hours as a bar with the fixed
/// appointments in it, each appointment named under the bar, and the free
/// time left. Shown where the must-do is asked, so the choice is made
/// against the day it has to fit in.
class EveningPlanDayShape extends StatelessWidget {
  const new({
    required this.day,
    required this.appointments,
    required this.workingDay,
    required this.freeMinutes,
    super.key,
  });

  /// The planned day's name, as the chat says it.
  final String day;
  final List<EveningAppointment> appointments;
  final ({DateTime start, DateTime end})? workingDay;
  final int? freeMinutes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final free = freeMinutes;
    final workingDay = this.workingDay;
    return EveningPlanCard(
      title: day,
      subtitle: [
        if (appointments.isEmpty)
          messages.dailyOsEveningPlanSpaceNoAppointments(day),
        if (free != null)
          messages.dailyOsEveningPlanSpaceFree(formatMinutesCompact(free)),
      ].join(' '),
      children: [
        if (workingDay != null)
          _DayBar(workingDay: workingDay, appointments: appointments),
        if (appointments.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step2,
            children: [
              for (final (index, appointment) in appointments.indexed)
                Row(
                  key: ValueKey('evening_plan_day_shape_$index'),
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      formatClockRange(
                        context,
                        appointment.start,
                        appointment.end,
                      ),
                      style: caption.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    SizedBox(width: tokens.spacing.step3),
                    Expanded(
                      child: Text(
                        appointment.title,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The working day as a track, each appointment a filled span of it, with
/// the day's first and last hour under its ends. Read by screen readers as
/// the appointment rows under it, so the bar itself says nothing.
class _DayBar extends StatelessWidget {
  const new({required this.workingDay, required this.appointments});

  final ({DateTime start, DateTime end}) workingDay;
  final List<EveningAppointment> appointments;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.lowEmphasis,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final (:start, :end) = workingDay;
    final span = end.difference(start).inMinutes;
    double at(DateTime time) => span <= 0
        ? 0
        : (time.difference(start).inMinutes / span).clamp(0, 1).toDouble();
    final radius = BorderRadius.circular(tokens.radii.xs);
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step1,
        children: [
          SizedBox(
            height: tokens.spacing.step4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tokens.colors.decorative.level01,
                          borderRadius: radius,
                        ),
                      ),
                    ),
                    for (final appointment in appointments)
                      if (at(appointment.end) > at(appointment.start))
                        Positioned(
                          left: at(appointment.start) * width,
                          width:
                              (at(appointment.end) - at(appointment.start)) *
                              width,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              // Busy time is no action: neutral, not teal.
                              color: tokens.colors.decorative.level03,
                              borderRadius: radius,
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatClock(context, start), style: caption),
              Text(formatClock(context, end), style: caption),
            ],
          ),
        ],
      ),
    );
  }
}

/// The plan as it stands, compact: the must-do over the further items, each
/// with its estimate, and the budget meter under them.
class EveningPlanSoFar extends StatelessWidget {
  const new({required this.plan, required this.day, super.key});

  final EveningPlanData plan;
  final String day;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanPageTitle(day),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.spacing.step3,
          children: [
            for (final (index, item) in plan.items.indexed)
              Row(
                key: ValueKey('evening_plan_so_far_${item.id}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index == 0)
                          Text(
                            messages.dailyOsEveningPlanMustDoLabel,
                            style: caption,
                          ),
                        Text(
                          item.title,
                          style:
                              (index == 0
                                      ? tokens
                                            .typography
                                            .styles
                                            .subtitle
                                            .subtitle2
                                      : tokens.typography.styles.body.bodySmall)
                                  .copyWith(
                                    color: tokens.colors.text.highEmphasis,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (item.estimateMinutes case final minutes?) ...[
                    SizedBox(width: tokens.spacing.step3),
                    Text(formatMinutesCompact(minutes), style: caption),
                  ],
                ],
              ),
          ],
        ),
        EveningPlanBudgetMeter(
          plannedMinutes: eveningPlanPlannedMinutes(plan),
          freeMinutes: plan.freeMinutes,
        ),
      ],
    );
  }
}
