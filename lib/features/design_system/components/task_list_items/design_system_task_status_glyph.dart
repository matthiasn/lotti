import 'package:flutter_svg/flutter_svg.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The colour a task's [status] is told apart by, for a glyph or a tint; as
/// text on its own tint it is too faint.
Color taskStatusAccent(DsTokens tokens, TaskStatus status) => switch (status) {
  TaskOpen() => tokens.colors.text.mediumEmphasis,
  TaskGroomed() || TaskInProgress() => tokens.colors.alert.info.defaultColor,
  TaskBlocked() || TaskRejected() => tokens.colors.alert.error.defaultColor,
  TaskOnHold() => tokens.colors.alert.warning.defaultColor,
  TaskDone() => tokens.colors.alert.success.defaultColor,
};

/// The one status mark of a task, tinted by [taskStatusAccent].
class DesignSystemTaskStatusGlyph extends StatelessWidget {
  const new({
    required this.status,
    this.size = IconSizes.s,
    super.key,
  });

  final TaskStatus status;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    switch (status) {
      TaskOpen() => 'assets/design_system/task_status_open.svg',
      TaskGroomed() => 'assets/design_system/task_status_groomed.svg',
      TaskInProgress() => 'assets/design_system/project_status_active.svg',
      TaskBlocked() => 'assets/design_system/task_status_blocked.svg',
      TaskOnHold() => 'assets/design_system/task_status_on_hold.svg',
      TaskDone() => 'assets/design_system/task_status_done.svg',
      TaskRejected() => 'assets/design_system/task_status_rejected.svg',
    },
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      taskStatusAccent(context.designTokens, status),
      BlendMode.srcIn,
    ),
  );
}
