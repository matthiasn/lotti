/// Dates and times in the **device's** conventions rather than the app's
/// language.
///
/// Language and region are separate settings on every platform Lotti runs on:
/// a phone can speak English and still write `20.9.2026, 19:08`. Formatting a
/// timestamp with `Localizations.localeOf(context)` ties the two together and
/// hands that phone `Sep 20, 2026 7:08 PM`, which is neither what it asked for
/// nor what any other app on it shows.
library;

import 'dart:io';

import 'package:intl/intl.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:lotti/utils/first_day_of_week.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Hands the host's own date and time patterns to every label below it, and
/// asks for them again whenever the host's settings may have changed.
///
/// Flutter's locale is the preferred *language* on macOS and iOS and ignores
/// `LC_TIME` on Linux, so a Mac in English with the Region set to Germany
/// looks American to Dart. Labels outside this scope, or before the host has
/// answered, are formatted by Flutter's locale.
class DeviceFormatsScope extends StatefulWidget {
  const new({
    required this.child,
    this.deviceRegion = const DeviceRegion(),
    this.environment,
    super.key,
  });

  final Widget child;
  final DeviceRegion deviceRegion;

  /// Stands in for [Platform.environment] in tests.
  final Map<String, String>? environment;

  @override
  State<DeviceFormatsScope> createState() => _DeviceFormatsScopeState();
}

class _DeviceFormatsScopeState extends State<DeviceFormatsScope>
    with WidgetsBindingObserver {
  DeviceDateFormats? _native;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Also runs when the 12/24-hour setting changes, which [build] reads.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _load();

  /// The Region can change without Flutter hearing of it, but not without the
  /// person leaving the app to change it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final formats = await widget.deviceRegion.dateFormats();
    if (mounted && formats != _native) setState(() => _native = formats);
  }

  @override
  Widget build(BuildContext context) {
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final timeLocale = isLinux
        ? _posixTimeLocale(widget.environment ?? Platform.environment)
        : null;
    return _DeviceFormats(
      formats:
          _native ??
          (timeLocale == null
              ? null
              : _formatsOf(
                  _intlLocale(
                    timeLocale,
                    fallback: Localizations.localeOf(context).toString(),
                  ),
                  use24Hour: use24Hour,
                )),
      child: widget.child,
    );
  }
}

class _DeviceFormats extends InheritedWidget {
  const new({required this.formats, required super.child});

  final DeviceDateFormats? formats;

  @override
  bool updateShouldNotify(_DeviceFormats oldWidget) =>
      formats != oldWidget.formats;
}

/// The locale a Linux session writes dates in (`de_DE`), or null when it names
/// none: `LC_ALL` over `LC_TIME` over `LANG`, as the C library reads them.
String? _posixTimeLocale(Map<String, String> environment) {
  final value = ['LC_ALL', 'LC_TIME', 'LANG']
      .map((name) => environment[name] ?? '')
      .firstWhere((value) => value.isNotEmpty, orElse: () => '');
  final locale = value.split(RegExp('[.@]')).first;
  return const {'', 'C', 'POSIX'}.contains(locale) ? null : locale;
}

/// Where English is written month first (CLDR: the regions that inherit from
/// `en` rather than from the day-first `en_001`).
const _monthFirstEnglishRegions = {
  'AS',
  'GU',
  'MH',
  'MP',
  'PH',
  'PR',
  'UM',
  'US',
  'VI',
};

/// The locale intl has data for that comes closest to [name].
///
/// Through [Intl.verifiedLocale] rather than a bare
/// [DateFormat.localeExists]: intl files symbols under the closest name it
/// has, so `de_DE` resolves to `de` and an existence check on `de_DE` answers
/// **false** — quietly handing a German phone English dates. English in a
/// region intl does not know (`en_DE`, `en_DK`) resolves to `en`, which is
/// American, so there it is British English.
String _intlLocale(String name, {required String fallback}) {
  // Apple appends settings: `en_US@rg=dezzzz`.
  final base = name.split('@').first;
  // Non-null by construction: `verifiedLocale` returns null only when
  // `onFailure` does, and this one always answers with [fallback].
  final locale = Intl.verifiedLocale(
    base,
    DateFormat.localeExists,
    onFailure: (_) => fallback,
  )!;
  final region = regionFromLocaleName(base);
  return locale == 'en' &&
          base.startsWith('en') &&
          region != null &&
          !_monthFirstEnglishRegions.contains(region)
      ? 'en_GB'
      : locale;
}

/// The locale to format dates and times with: the platform's as Flutter knows
/// it, resolved the way intl resolves it. Falls back to the app's locale when
/// the platform's has no data at all.
String deviceFormatLocale(BuildContext context) => _intlLocale(
  WidgetsBinding.instance.platformDispatcher.locale.toString(),
  fallback: Localizations.localeOf(context).toString(),
);

DeviceDateFormats _formatsOf(String locale, {required bool use24Hour}) {
  // Not `jm` alone: `DateFormat.jm('en_US')` is hard-wired to 12-hour, so
  // 19:08 would read back as "7:08 PM" on a 24-hour device. A locale with no
  // AM/PM form (German, Czech, …) stays 24-hour whatever the device says.
  final date = DateFormat.yMd(locale).pattern!;
  final time =
      (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale)).pattern!;
  final longDate = DateFormat.yMMMMEEEEd(locale).pattern!;
  final longTime =
      (use24Hour ? DateFormat.Hms(locale) : DateFormat.jms(locale)).pattern!;
  return (
    locale: locale,
    date: date,
    time: time,
    dateTime: '$date, $time',
    longDateTime: '$longDate, $longTime z',
  );
}

final _patternPart = RegExp("'(?:[^']|'')*'|y+|[bB]+|[zOvV]+");

String _label(
  BuildContext context,
  DateTime date,
  String Function(DeviceDateFormats formats) pattern,
) {
  final formats =
      context.dependOnInheritedWidgetOfExactType<_DeviceFormats>()?.formats ??
      _formatsOf(
        deviceFormatLocale(context),
        use24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
      );
  final local = date.toLocal();
  // What intl cannot write itself: it knows no timezone names and no day
  // periods beyond AM and PM. The year is always whole, because a journal
  // spans decades and `12/11/10` could be any of three dates.
  final intlPattern = pattern(formats).replaceAllMapped(
    _patternPart,
    (part) => switch (part[0]![0]) {
      "'" => part[0]!,
      'y' => 'y',
      'b' || 'B' => 'a',
      _ => "'${gmtOffsetLabel(local.timeZoneOffset)}'",
    },
  );
  return DateFormat(
    intlPattern,
    _intlLocale(
      formats.locale,
      fallback: Localizations.localeOf(context).toString(),
    ),
  ).format(local);
}

/// `GMT+1`, `GMT-3:30`, `GMT`.
@visibleForTesting
String gmtOffsetLabel(Duration offset) {
  final minutes = offset.inMinutes.abs();
  if (minutes == 0) return 'GMT';
  final rest = minutes % 60;
  return 'GMT${offset.isNegative ? '-' : '+'}${minutes ~/ 60}'
      '${rest == 0 ? '' : ':${rest.toString().padLeft(2, '0')}'}';
}

/// A wall-clock reading on the device's own clock: `19:08` where it is set to
/// 24 hours, `7:08 PM` where it is not.
String deviceClockLabel(BuildContext context, DateTime date) =>
    _label(context, date, (formats) => formats.time);

/// The date alone, numerically, in the device's order: `20.9.2026`,
/// `9/20/2026`, `2026/9/20`.
///
/// Numeric rather than `yMMMd` on purpose: digits carry no language, so a
/// German phone running an English app gets German *order* without German
/// month names appearing mid-sentence.
String deviceDateLabel(BuildContext context, DateTime date) =>
    _label(context, date, (formats) => formats.date);

/// Date and clock together, the way the device joins them:
/// `29.12.2026, 20:51`.
String deviceTimestampLabel(BuildContext context, DateTime date) =>
    _label(context, date, (formats) => formats.dateTime);

/// Everything the device's long format says, down to the second and the
/// timezone: `Tuesday, 29. December 2026 at 20:51:53 GMT+1`.
String deviceLongTimestampLabel(BuildContext context, DateTime date) =>
    _label(context, date, (formats) => formats.longDateTime);

final _isoDayOrLinkTarget = RegExp(
  // A URL is kept whole — a date in it is the URL's: a markdown link's
  // target (one level of parentheses inside it), an autolink, a bare URL.
  r'\]\((?:[^()\n]|\([^()\n]*\))*\)'
  '|'
  r'<[a-zA-Z][a-zA-Z0-9+.-]*:[^>\s]*>'
  '|'
  r'\b[a-zA-Z][a-zA-Z0-9+.-]*://[^\s<>()\[\]]+'
  '|'
  r'(?<![\d-])(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})(?![\d-])',
);

/// [text] with every calendar day written as `YYYY-MM-DD` in it put as
/// [format] puts it — outside URLs, and only a day that exists.
///
/// An agent copies dates as its tools give them, ISO; the screen and the
/// voice each write them for the person: [deviceDateLabel] on screen, a
/// spoken date aloud.
String replaceIsoDays(String text, String Function(DateTime day) format) =>
    text.replaceAllMapped(_isoDayOrLinkTarget, (match) {
      final m = match as RegExpMatch;
      final year = m.namedGroup('year');
      if (year == null) return m[0]!;
      final month = int.parse(m.namedGroup('month')!);
      final dayOfMonth = int.parse(m.namedGroup('day')!);
      final day = DateTime(int.parse(year), month, dayOfMonth);
      // DateTime rolls 2026-02-30 over into March: that is no day at all.
      if (day.month != month || day.day != dayOfMonth) return m[0]!;
      return format(day);
    });
