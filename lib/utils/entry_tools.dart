import 'package:intl/intl.dart';
import 'package:lotti/classes/dashboard_health_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:material_ui/material_ui.dart';

NumberFormat nf = NumberFormat('###.##');

/// Whole-number formatter for metrics where decimals add noise (kcal, steps).
NumberFormat nfWhole = NumberFormat('###');

/// The span between an entry's `dateFrom` and `dateTo` (e.g. a timer's elapsed
/// time).
Duration entryDuration(JournalEntity journalEntity) {
  return journalEntity.meta.dateTo.difference(journalEntity.meta.dateFrom);
}

/// Whether a [span] is long enough to read as a deliberate time recording
/// rather than an instant note. Entries are created with `dateFrom == dateTo`
/// (give or take a little creation latency), so anything under a minute is
/// treated as a point in time, not a tracked interval.
bool isTimeRecordingSpan(Duration span) => span >= const Duration(minutes: 1);

/// Formats a duration as zero-padded `H:MM:SS`, dropping sub-second precision;
/// returns an empty string for null. See [formatRangeDuration] for the
/// day-aware, seconds-less variant used by the date-time editor.
/// Elapsed time as every clock in the app writes it — a running timer, a
/// recording, a saved take's length, a playback position: `mm:ss` under an
/// hour, `hh:mm:ss` from then on, clamped to `00:00`…`99:59:59`.
String formatElapsed(Duration duration) {
  final clampedSeconds = duration.inSeconds.clamp(0, 359999);
  final hours = clampedSeconds ~/ 3600;
  final minutes = (clampedSeconds % 3600) ~/ 60;
  final seconds = clampedSeconds % 60;
  String two(int value) => value.toString().padLeft(2, '0');
  if (hours > 0) return '${two(hours)}:${two(minutes)}:${two(seconds)}';
  return '${two(minutes)}:${two(seconds)}';
}

String formatDuration(Duration? duration) {
  if (duration == null) {
    return '';
  }

  var durationString = duration.toString().split('.').first;

  if (durationString.substring(1, 2) == ':') {
    durationString = '0$durationString';
  }

  return durationString;
}

/// Formats a span as a compact, multi-day-aware readout (e.g. `45m`, `1h 30m`,
/// `1d 7h 45m`) for the start/end date-time editor.
///
/// Unlike [formatDuration] (which renders `H:MM:SS` and would show a multi-day
/// span as `31:45:00`), this drops seconds and rolls whole days into a `d`
/// component. A non-positive span returns `0m`; callers gate truly invalid
/// (negative) ranges separately, so this never needs to render a sign.
String formatRangeDuration(Duration duration) {
  if (duration <= Duration.zero) {
    return '0m';
  }
  final days = duration.inDays;
  final hours = duration.inHours % 24;
  final minutes = duration.inMinutes % 60;
  final parts = <String>[
    if (days > 0) '${days}d',
    if (hours > 0) '${hours}h',
    if (minutes > 0) '${minutes}m',
  ];
  return parts.isEmpty ? '0m' : parts.join(' ');
}

/// Treats a nullable flag (e.g. `meta.private`/`meta.starred`) as false when
/// unset.
bool fromNullableBool(bool? value) {
  if (value != null) {
    return value;
  } else {
    return false;
  }
}

DateFormat df = DateFormat('yyyy-MM-dd HH:mm:ss');
DateFormat dfShorter = DateFormat('yyyy-MM-dd HH:mm');
DateFormat dfYmd = DateFormat('yyyy-MM-dd');
DateFormat hhMmFormat = DateFormat('HH:mm');

/// Strips the `HealthDataType.` enum prefix for display.
String formatType(String s) => s.replaceAll('HealthDataType.', '');

/// Strips the `HealthDataUnit.` enum prefix for display.
String formatUnit(String s) => s.replaceAll('HealthDataUnit.', '');

/// Human-readable name for a health/quantitative data type, e.g.
/// `HealthDataType.BLOOD_PRESSURE_SYSTOLIC` → `Systolic Blood Pressure`.
///
/// Prefers the curated [healthTypes] registry (which also feeds dashboards);
/// falls back to a title-cased version of the stripped enum name so unknown
/// types never surface raw `SCREAMING_SNAKE` identifiers.
String humanHealthTypeName(String dataType) {
  final fromConfig = healthTypes[dataType]?.displayName;
  if (fromConfig != null && fromConfig.isNotEmpty) {
    return fromConfig;
  }
  // Named after an opaque id, which says nothing to a reader.
  if (isMedicationDataType(dataType)) return 'Medication';
  return _titleCaseTokens(formatType(dataType));
}

/// Human-readable unit for a quantitative entry, e.g. `mmHg`, `bpm`, `kg`.
///
/// Prefers the curated [healthTypes] registry unit; falls back to a cleaned-up
/// version of the stored `HealthDataUnit.*` enum so raw identifiers like
/// `MILLIMETER_OF_MERCURY` never reach the UI.
String humanHealthUnit(QuantitativeData qd) {
  final fromConfig = healthTypes[qd.dataType]?.unit;
  if (fromConfig != null && fromConfig.isNotEmpty) {
    return fromConfig;
  }
  return _titleCaseTokens(formatUnit(qd.unit)).toLowerCase();
}

/// Human-readable workout activity name, e.g. `running` → `Running`,
/// `functionalStrengthTraining` → `Functional Strength Training`.
String humanWorkoutType(String workoutType) => _titleCaseTokens(workoutType);

/// Splits a `camelCase` / `SNAKE_CASE` / `dot.separated` identifier into
/// space-separated, title-cased words.
String _titleCaseTokens(String raw) {
  final spaced = raw
      .replaceAll(RegExp('[_.]'), ' ')
      .replaceAllMapped(
        RegExp('([a-z0-9])([A-Z])'),
        (m) => '${m[1]} ${m[2]}',
      );
  return spaced
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map(
        (w) => w.length == 1
            ? w.toUpperCase()
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
      )
      .join(' ');
}

/// A full, locale-aware timestamp for list cards, in the **device's** own
/// conventions — `20.9.2026, 19:08` on a German phone, whatever language the
/// app is running in. See `device_datetime.dart` for why that is not the
/// app's locale.
String entryDateLabel(BuildContext context, DateTime date) =>
    deviceTimestampLabel(context, date);

/// Renders a quantitative (health) entry as `type: value unit`, handling both
/// cumulative and discrete data shapes.
String entryTextForQuant(QuantitativeEntry qe) {
  final qd = qe.data;
  // At most one decimal — "94.5 kg", not a spurious "94.49 kg".
  final value = (qd.value * 10).roundToDouble() / 10;
  return '${humanHealthTypeName(qd.dataType)}: '
      '${nf.format(value)} ${humanHealthUnit(qd)}';
}

/// Multi-line workout summary (type, energy in kcal, duration in minutes);
/// omit the leading type line by passing `includeTitle: false`.
String entryTextForWorkout(
  WorkoutData data, {
  bool includeTitle = true,
}) {
  final duration = data.dateTo.difference(data.dateFrom);
  // The activity as a title ("Running", "Functional Strength Training"), the
  // same reading the journal card gives it — not a bare identifier.
  final heading = humanWorkoutType(data.workoutType);
  final title = includeTitle ? '$heading\n' : '';
  final energy = data.energy ?? 0;

  // Sentence-case labels so the workout lines match the other value cards
  // (Coverage / Weight); whole-number energy (632, not 632.02) keeps numeric
  // precision sane.
  return '$title'
      'Energy: ${nfWhole.format(energy)} kcal\n'
      'Duration: ${duration.inMinutes} min';
}

/// Renders a measurement as `name: value unit` using the measurable type's
/// display name and unit.
/// "Weight: 94.49 kg", or "Hydration: Clear" for a choice recording.
///
/// [removedChoiceLabel] stands in for a choice the definition no longer
/// lists; see [measurementValueLabel].
String entryTextForMeasurable(
  MeasurementData data,
  MeasurableDataType dataType, {
  String? removedChoiceLabel,
}) {
  final value = measurementValueLabel(
    data,
    dataType,
    removedChoiceLabel: removedChoiceLabel,
  );
  return '${dataType.displayName}: $value';
}

/// The recorded value as a user reads it.
///
/// A measurement that carries a [MeasurementData.choiceId] is a choice
/// recording and reads as that choice's current title — the data, not the
/// definition's kind, decides, so a numeric entry recorded before a
/// measurable was switched to choices still reads as its number. A choice
/// the definition no longer lists at all reads as [removedChoiceLabel], or
/// nothing when none is given (the search index has no words to spare for
/// it).
///
/// Numbers keep conventional formatting: no space before a percent sign
/// ("55%"), a space before word units ("94.49 kg"), the bare number without
/// a unit.
String measurementValueLabel(
  MeasurementData data,
  MeasurableDataType dataType, {
  String? removedChoiceLabel,
}) {
  final choiceId = data.choiceId;
  if (choiceId != null) {
    return dataType.choiceById(choiceId)?.title ?? removedChoiceLabel ?? '';
  }
  final unit = dataType.unitName;
  final separator = unit == '%' || unit.isEmpty ? '' : ' ';
  return '${nf.format(data.value)}$separator$unit';
}
