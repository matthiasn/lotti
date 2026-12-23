import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:lotti/classes/projects_overview_models.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/lists/grouped_card_row_surface.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/projects/ui/widgets/shared_widgets.dart';
import 'package:lotti/features/projects/ui/widgets/showcase/showcase_palette.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A single project row in the list, with task-progress ring, task count,
/// due label, total time tracked, and status tag. A project whose agent summary is out of date
/// says so first on its meta line. With [showInferenceProfile], a project that
/// has an agent also shows that agent's inference profile as a pill.
class ProjectRow extends StatelessWidget {
  const new({
    required this.item,
    required this.selected,
    required this.topOverlap,
    required this.bottomOverlap,
    required this.onHoverChanged,
    required this.onTap,
    this.showInferenceProfile = false,
    this.backgroundTopInset = 0,
    this.backgroundBottomInset = 0,
    super.key,
  });

  final ProjectListItemData item;
  final bool selected;
  final double topOverlap;
  final double bottomOverlap;
  final double backgroundTopInset;
  final double backgroundBottomInset;
  final ValueChanged<bool> onHoverChanged;
  final VoidCallback onTap;
  final bool showInferenceProfile;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final metaStyle = tokens.typography.styles.others.caption.copyWith(
      color: ShowcasePalette.lowText(context),
    );
    final projectId = item.project.meta.id;
    final oneLiner = item.oneLiner;
    final timeSpent = item.taskRollup.timeSpent;

    final row = GroupedCardRowSurface(
      key: key ?? ValueKey('project-row-surface-$projectId'),
      rowKey: ValueKey('project-overview-row-$projectId'),
      backgroundKey: ValueKey('project-row-background-$projectId'),
      selected: selected,
      hoverColor: ShowcasePalette.hoverFill(context),
      selectedColor: ShowcasePalette.selectedRow(context),
      topOverlap: topOverlap,
      bottomOverlap: bottomOverlap,
      backgroundTopInset: backgroundTopInset,
      backgroundBottomInset: backgroundBottomInset,
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step4,
        tokens.spacing.step4,
        tokens.spacing.step4,
        tokens.spacing.step4,
      ),
      onHoverChanged: onHoverChanged,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.project.data.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: ShowcasePalette.highText(context),
                  ),
                ),
                if (oneLiner != null && oneLiner.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    oneLiner,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: ShowcasePalette.lowText(context),
                    ),
                  ),
                ],
                SizedBox(height: tokens.spacing.step1),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: metaStyle,
                    children: [
                      if (item.reportStale)
                        ..._outOfDateSpans(context, metaStyle, projectId),
                      ..._metaSpans(context, metaStyle, item),
                    ],
                  ),
                ),
                // On its own line: the meta line above is already full on a
                // phone and would cut the total off.
                if (item.taskRollup.totalTaskCount > 0) ...[
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    context.messages.projectTimeTracked(
                      context.messages
                          .designSystemMyDailyDurationHoursMinutesCompact(
                            timeSpent.inHours,
                            timeSpent.inMinutes.remainder(60),
                          ),
                    ),
                    style: metaStyle,
                  ),
                ],
                if (showInferenceProfile &&
                    item.hasProjectAgent &&
                    item.inferenceProfileLoaded) ...[
                  SizedBox(height: tokens.spacing.step2),
                  ProjectInferenceProfilePill(
                    key: ValueKey('project-row-profile-$projectId'),
                    profileName: item.inferenceProfileName,
                    missing: item.inferenceProfileMissing,
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: tokens.spacing.step4),
          ProjectStatusLabel(status: item.status),
        ],
      ),
    );
    final detailFocusController = ListDetailFocusTraversal.maybeOf(context);
    if (detailFocusController == null) return row;

    return AppCommandScope(
      handlers: {
        AppCommandId.expand: AppCommandHandler(
          invoke: (_) {
            onTap();
            detailFocusController.focusDetails();
          },
        ),
      },
      child: row,
    );
  }
}

/// Informational tag naming the inference profile a project agent is
/// assigned, or a muted "no inference profile" placeholder when
/// [profileName] is `null`.
///
/// When [missing], the agent is assigned a profile that no longer exists, so
/// its wakes cannot run: that reads as a warning, not as the harmless
/// placeholder.
class ProjectInferenceProfilePill extends StatelessWidget {
  const new({
    required this.profileName,
    this.missing = false,
    super.key,
  });

  final String? profileName;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    if (missing) {
      return DsPill(
        variant: DsPillVariant.tinted,
        shape: DsPillShape.tag,
        color: tokens.colors.alert.warning.defaultColor,
        labelColor: tokens.colors.text.highEmphasis,
        label: context.messages.projectsInferenceProfileMissing,
        leading: Icon(
          LottiIcons.warning,
          size: tokens.spacing.step5,
          color: tokens.colors.alert.warning.ink,
        ),
      );
    }
    final name = profileName;
    final iconColor = name == null
        ? tokens.colors.text.mediumEmphasis
        : tokens.colors.interactive.enabled;
    return DsPill(
      variant: name == null ? DsPillVariant.muted : DsPillVariant.filled,
      shape: DsPillShape.tag,
      label: name ?? context.messages.projectsInferenceProfileNone,
      leading: Icon(
        LottiIcons.aiModel,
        size: tokens.spacing.step5,
        color: iconColor,
      ),
    );
  }
}

/// "⚠ Out of date · ", leading the meta line of a project whose agent summary
/// is waiting for its next update.
List<InlineSpan> _outOfDateSpans(
  BuildContext context,
  TextStyle metaStyle,
  String projectId,
) {
  final tokens = context.designTokens;
  final warning = tokens.colors.alert.warning.defaultColor;
  return [
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Icon(
        LottiIcons.warning,
        key: ValueKey('project-row-out-of-date-$projectId'),
        size: tokens.spacing.step5,
        color: warning,
      ),
    ),
    TextSpan(
      text: ' ${context.messages.taskAgentStatusOutOfDate}',
      style: metaStyle.copyWith(color: warning),
    ),
    TextSpan(text: ' · ', style: metaStyle),
  ];
}

List<InlineSpan> _metaSpans(
  BuildContext context,
  TextStyle metaStyle,
  ProjectListItemData item,
) {
  final tokens = context.designTokens;
  final taskCount = context.messages.settingsCategoriesTaskCount(
    item.taskRollup.totalTaskCount,
  );
  final dueLabel = item.targetDate == null
      ? context.messages.projectShowcaseOngoing
      : context.messages.projectShowcaseDueDate(
          DateFormat.MMMd(
            Localizations.localeOf(context).toString(),
          ).format(item.targetDate!),
        );

  if (item.taskRollup.totalTaskCount == 0) {
    return [
      TextSpan(
        text: '${context.messages.projectTaskProgressNone} · $dueLabel',
        style: metaStyle,
      ),
    ];
  }

  return [
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: _TinyProgressRing(
        key: ValueKey(
          'project-row-progress-ring-${item.project.meta.id}',
        ),
        progress: item.taskRollup.completionRatio,
        progressColor: tokens.colors.interactive.enabled,
        trackColor: ShowcasePalette.highText(
          context,
        ).withValues(alpha: 0.12),
      ),
    ),
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: SizedBox(width: tokens.spacing.step1),
    ),
    TextSpan(
      text: '${item.taskRollup.completionPercent}% · ',
      style: metaStyle,
    ),
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Icon(
        LottiIcons.checkAll,
        size: tokens.typography.lineHeight.caption,
        color: ShowcasePalette.lowText(context),
      ),
    ),
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: SizedBox(width: tokens.spacing.step1),
    ),
    TextSpan(text: '$taskCount · $dueLabel', style: metaStyle),
  ];
}

class _TinyProgressRing extends StatelessWidget {
  const new({
    required this.progress,
    required this.progressColor,
    required this.trackColor,
    super.key,
  });

  final double progress;
  final Color progressColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: IconSizes.s,
      child: CustomPaint(
        painter: _TinyProgressRingPainter(
          progress: progress,
          trackColor: trackColor,
          progressColor: progressColor,
        ),
      ),
    );
  }
}

class _TinyProgressRingPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = BorderWidths.emphasis;
    const inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawArc(rect, -math.pi / 2, math.pi * 2, false, trackPaint)
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
  }

  @override
  bool shouldRepaint(covariant _TinyProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
