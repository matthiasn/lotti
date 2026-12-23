import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/geolocation.dart';

part 'project_data.freezed.dart';
part 'project_data.g.dart';

@freezed
sealed class ProjectStatus with _$ProjectStatus {
  const factory open({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectOpen;

  const factory active({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectActive;

  /// Project that is not closed, but has no time actively scheduled for it.
  /// Monitored projects are only touched when something comes up before they
  /// can be declared done — they are excluded from day planning.
  const factory monitoring({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectMonitoring;

  const factory onHold({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    required String reason,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectOnHold;

  const factory completed({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectCompleted;

  const factory archived({
    required String id,
    required DateTime createdAt,
    required int utcOffset,
    String? timezone,
    Geolocation? geolocation,
  }) = ProjectArchived;

  factory fromJson(Map<String, dynamic> json) => _$ProjectStatusFromJson(json);
}

@freezed
abstract class ProjectData with _$ProjectData {
  const factory({
    required String title,
    required ProjectStatus status,
    required DateTime dateFrom,
    required DateTime dateTo,
    @Default([]) List<ProjectStatus> statusHistory,
    DateTime? targetDate,

    /// Inference profile ID for the project agent.
    String? profileId,

    /// ID of a linked JournalImage to use as cover art.
    String? coverArtId,

    /// Horizontal offset for square thumbnail crop from 2:1 cover art.
    @Default(0.5) double coverArtCropX,
  }) = _ProjectData;

  factory fromJson(Map<String, dynamic> json) => _$ProjectDataFromJson(json);
}

extension ProjectStatusExtension on ProjectStatus {
  String get toDbString => switch (this) {
    ProjectOpen() => 'OPEN',
    ProjectActive() => 'ACTIVE',
    ProjectMonitoring() => 'MONITORING',
    ProjectOnHold() => 'ON HOLD',
    ProjectCompleted() => 'COMPLETED',
    ProjectArchived() => 'ARCHIVED',
  };

  /// Human-readable label for display and agent output.
  String get label => switch (this) {
    ProjectOpen() => 'Open',
    ProjectActive() => 'Active',
    ProjectMonitoring() => 'Monitoring',
    ProjectOnHold() => 'On Hold',
    ProjectCompleted() => 'Completed',
    ProjectArchived() => 'Archived',
  };
}

extension ProjectDataEnd on ProjectData {
  /// The status that ended the project, or null while it runs. One archived
  /// straight after it was completed ended when it was completed; one that ran
  /// on in between ended when it was archived.
  ProjectStatus? get end => switch (status) {
    ProjectCompleted() => status,
    ProjectArchived() => switch (statusHistory.lastOrNull) {
      final ProjectCompleted completed => completed,
      _ => status,
    },
    _ => null,
  };
}
