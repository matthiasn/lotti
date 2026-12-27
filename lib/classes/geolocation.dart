import 'package:freezed_annotation/freezed_annotation.dart';

part 'geolocation.freezed.dart';
part 'geolocation.g.dart';

@freezed
abstract class Geolocation with _$Geolocation {
  const factory({
    required DateTime createdAt,
    required double latitude,
    required double longitude,
    required String geohashString,
    int? utcOffset,
    String? timezone,
    double? accuracy,
    double? speed,
    double? speedAccuracy,
    double? heading,
    double? headingAccuracy,
    double? altitude,
  }) = _Geolocation;

  factory fromJson(Map<String, dynamic> json) => _$GeolocationFromJson(json);
}

extension GeolocationPlot on Geolocation {
  /// Whether this is a place a map can show: finite, on the globe, and not the
  /// latitude 0 a source without a fix reports.
  bool get isPlottable =>
      latitude != 0 && latitude.abs() <= 90 && longitude.abs() <= 180;

  /// How far around it the real place can be, in metres, when all that is
  /// known is the town or the region. Null for a place that is as good as
  /// exact, as one from a phone is.
  double? get reach => (accuracy ?? 0) >= 1000 ? accuracy : null;
}
