/// Where a tap on a home screen widget leads.
sealed class HomeWidgetLink {
  const new();

  /// The link a widget URL stands for, or null for any other URL.
  ///
  /// Widgets open `lotti://capture/<voice|note|photo|task>`,
  /// `lotti://tasks[/<id>]` and `lotti://habits`, each with a `homeWidget`
  /// query item, which is how the plugin tells them apart from other URLs.
  static HomeWidgetLink? parse(Uri? uri) {
    if (uri == null || uri.scheme != 'lotti') return null;
    final segment = uri.pathSegments.firstOrNull;
    return switch (uri.host) {
      'capture' => switch (segment) {
        'voice' => const CaptureLink(CaptureKind.voice),
        'note' => const CaptureLink(CaptureKind.note),
        'photo' => const CaptureLink(CaptureKind.photo),
        'task' => const CaptureLink(CaptureKind.task),
        _ => null,
      },
      'tasks' => TasksLink(segment),
      'habits' => const HabitsLink(),
      _ => null,
    };
  }
}

enum CaptureKind { voice, note, photo, task }

final class CaptureLink extends HomeWidgetLink {
  const new(this.kind);

  final CaptureKind kind;
}

/// The task list, or one task when [taskId] is set.
final class TasksLink extends HomeWidgetLink {
  const new(this.taskId);

  final String? taskId;
}

final class HabitsLink extends HomeWidgetLink {
  const new();
}
