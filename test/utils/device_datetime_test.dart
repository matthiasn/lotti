import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

import '../widget_test_utils.dart';

/// Answers for a host, and can be changed the way a person changes System
/// Settings while the app is running.
class _FakeHost extends DeviceRegion {
  new(this.formats);

  DeviceDateFormats? formats;

  @override
  Future<DeviceDateFormats?> dateFormats() async => formats;
}

/// A Mac in English (US) with the Region set to Germany.
const DeviceDateFormats _germanRegion = (
  locale: 'en_US@rg=dezzzz',
  date: 'dd.MM.y',
  time: 'HH:mm',
  dateTime: 'dd.MM.y, HH:mm',
  longDateTime: "EEEE, d. MMMM y 'at' HH:mm:ss z",
);

const DeviceDateFormats _americanRegion = (
  locale: 'en_US',
  date: 'M/d/yy',
  time: 'h:mm\u202Fa',
  dateTime: 'M/d/yy, h:mm\u202Fa',
  longDateTime: "EEEE, MMMM d, y 'at' h:mm:ss\u202Fa z",
);

void main() {
  final at = DateTime(2026, 9, 20, 19, 8);

  /// Renders [build] under an app whose language is English, so every
  /// assertion below is about what the DEVICE contributes.
  Future<String> englishApp(
    WidgetTester tester,
    String Function(BuildContext context) build, {
    bool use24Hour = false,
  }) async {
    late String result;
    await tester.pumpWidget(
      makeTestableWidget(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(alwaysUse24HourFormat: use24Hour),
            child: Builder(
              builder: (inner) {
                result = build(inner);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    return result;
  }

  void onDevice(WidgetTester tester, Locale locale) {
    tester.platformDispatcher.localeTestValue = locale;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  }

  group('deviceFormatLocale', () {
    // intl files symbols under the closest name it has, so `de_DE` resolves
    // to `de`. A bare DateFormat.localeExists('de_DE') answers false, and the
    // fallback then hands a German phone English dates — the bug this
    // resolution exists to avoid.
    testWidgets('resolves a region the way intl stores it', (tester) async {
      await initializeDateFormatting('de_DE');
      onDevice(tester, const Locale('de', 'DE'));

      expect(await englishApp(tester, deviceFormatLocale), 'de');
    });

    testWidgets('falls back to the app when the device has no data', (
      tester,
    ) async {
      // A locale intl has never heard of.
      onDevice(tester, const Locale('zz', 'ZZ'));

      expect(await englishApp(tester, deviceFormatLocale), 'en');
    });
  });

  group('deviceDateLabel', () {
    testWidgets('takes the order from the phone, not the app', (tester) async {
      await initializeDateFormatting('de_DE');
      onDevice(tester, const Locale('de', 'DE'));

      expect(
        await englishApp(tester, (context) => deviceDateLabel(context, at)),
        '20.9.2026',
      );
    });

    testWidgets('an English phone still reads month first', (tester) async {
      onDevice(tester, const Locale('en', 'US'));

      expect(
        await englishApp(tester, (context) => deviceDateLabel(context, at)),
        '9/20/2026',
      );
    });
  });

  group('deviceClockLabel', () {
    // DateFormat.jm('en_US') is hard-wired to 12-hour, so this is the half
    // the locale alone cannot answer.
    testWidgets('a 24-hour phone gets a 24-hour clock', (tester) async {
      onDevice(tester, const Locale('en', 'US'));

      expect(
        await englishApp(
          tester,
          (context) => deviceClockLabel(context, at),
          use24Hour: true,
        ),
        '19:08',
      );
    });

    testWidgets('a 12-hour phone keeps the meridiem', (tester) async {
      onDevice(tester, const Locale('en', 'US'));

      final label = await englishApp(
        tester,
        (context) => deviceClockLabel(context, at),
      );

      expect(label, contains('7:08'));
      expect(label, contains('PM'));
    });
  });

  // The case that started this: an English app on a German phone.
  testWidgets('deviceTimestampLabel reads as the phone would write it', (
    tester,
  ) async {
    await initializeDateFormatting('de_DE');
    onDevice(tester, const Locale('de', 'DE'));

    expect(
      await englishApp(
        tester,
        (context) => deviceTimestampLabel(context, at),
        use24Hour: true,
      ),
      '20.9.2026, 19:08',
    );
  });

  group('gmtOffsetLabel', () {
    test('drops empty minutes and keeps the sign', () {
      expect(gmtOffsetLabel(Duration.zero), 'GMT');
      expect(gmtOffsetLabel(const Duration(hours: 1)), 'GMT+1');
      expect(gmtOffsetLabel(const Duration(hours: 5, minutes: 30)), 'GMT+5:30');
      expect(
        gmtOffsetLabel(-const Duration(hours: 3, minutes: 30)),
        'GMT-3:30',
      );
    });
  });

  group('English outside the United States', () {
    testWidgets('is written day first', (tester) async {
      onDevice(tester, const Locale('en', 'DE'));

      expect(await englishApp(tester, deviceFormatLocale), 'en_GB');
      expect(
        await englishApp(tester, (context) => deviceDateLabel(context, at)),
        '20/09/2026',
      );
    });
  });

  group('DeviceFormatsScope', () {
    final evening = DateTime(2026, 12, 29, 20, 51, 53);
    final zone = gmtOffsetLabel(evening.timeZoneOffset);

    Future<void> pumpLabels(
      WidgetTester tester,
      DeviceRegion host, {
      Map<String, String> environment = const {},
      bool use24Hour = false,
    }) async {
      // What Flutter reports on a Mac in English, whatever the Region.
      // Only when it differs: setting it again tells the scope that the locale
      // changed, which would hide whether anything else makes it reload.
      if (tester.platformDispatcher.locale != const Locale('en', 'US')) {
        onDevice(tester, const Locale('en', 'US'));
      }
      await tester.pumpWidget(
        makeTestableWidget(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(alwaysUse24HourFormat: use24Hour),
              child: DeviceFormatsScope(
                deviceRegion: host,
                environment: environment,
                child: Builder(
                  builder: (inner) => Column(
                    children: [
                      for (final label in [
                        deviceDateLabel,
                        deviceClockLabel,
                        deviceTimestampLabel,
                        deviceLongTimestampLabel,
                      ])
                        Text(label(inner, evening)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    List<String?> labels(WidgetTester tester) => [
      for (final text in tester.widgetList<Text>(find.byType(Text))) text.data,
    ];

    testWidgets('an English Mac in Germany writes German dates in English', (
      tester,
    ) async {
      await pumpLabels(tester, _FakeHost(_germanRegion));

      expect(labels(tester), [
        '29.12.2026',
        '20:51',
        '29.12.2026, 20:51',
        'Tuesday, 29. December 2026 at 20:51:53 $zone',
      ]);
    });

    testWidgets('a 12-hour American host keeps its meridiem, with the whole '
        'year', (tester) async {
      await pumpLabels(tester, _FakeHost(_americanRegion));

      expect(labels(tester), [
        '12/29/2026',
        '8:51\u202FPM',
        '12/29/2026, 8:51\u202FPM',
        'Tuesday, December 29, 2026 at 8:51:53\u202FPM $zone',
      ]);
    });

    testWidgets('a day period intl does not know is read as AM and PM, and '
        'words in quotes are left alone', (tester) async {
      await pumpLabels(
        tester,
        _FakeHost((
          locale: 'en-GB',
          date: "d MMM 'yy zb'",
          time: 'h:mm B',
          dateTime: 'd/M/yyyy',
          longDateTime: 'zzzz',
        )),
      );

      expect(labels(tester), ['29 Dec yy zb', '8:51 pm', '29/12/2026', zone]);
    });

    testWidgets('returning from System Settings picks up the new format', (
      tester,
    ) async {
      final host = _FakeHost(_americanRegion);
      await pumpLabels(tester, host);

      host.formats = _germanRegion;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();

      expect(find.text('29.12.2026, 20:51'), findsOneWidget);
    });

    testWidgets('a changed 24-hour setting or locale asks the host again', (
      tester,
    ) async {
      final host = _FakeHost(_americanRegion);
      await pumpLabels(tester, host);

      host.formats = _germanRegion;
      await pumpLabels(tester, host, use24Hour: true);
      await tester.pump();
      expect(find.text('20:51'), findsOneWidget);

      host.formats = _americanRegion;
      tester.binding.handleLocaleChanged();
      await tester.pump();
      await tester.pump();
      expect(find.text('8:51\u202FPM'), findsOneWidget);
    });

    group('on Linux', () {
      setUp(() {
        final isLinux = platform.isLinux;
        platform.isLinux = true;
        addTearDown(() => platform.isLinux = isLinux);
      });

      testWidgets('LC_TIME decides, not the language', (tester) async {
        await initializeDateFormatting('de_DE');
        await pumpLabels(
          tester,
          _FakeHost(null),
          environment: {'LANG': 'en_US.UTF-8', 'LC_TIME': 'de_DE.UTF-8'},
        );

        expect(labels(tester), [
          '29.12.2026',
          '20:51',
          '29.12.2026, 20:51',
          'Dienstag, 29. Dezember 2026, 20:51:53 $zone',
        ]);
      });

      testWidgets('LC_ALL wins, and the desktop clock setting applies', (
        tester,
      ) async {
        const environment = {
          'LC_ALL': 'en_US.UTF-8',
          'LC_TIME': 'de_DE.UTF-8',
        };
        await pumpLabels(tester, _FakeHost(null), environment: environment);
        expect(labels(tester).first, '12/29/2026');
        expect(labels(tester)[1], contains('PM'));

        await pumpLabels(
          tester,
          _FakeHost(null),
          environment: environment,
          use24Hour: true,
        );
        expect(labels(tester)[2], '12/29/2026, 20:51');
      });

      testWidgets('a session that names no locale leaves it to Flutter', (
        tester,
      ) async {
        await pumpLabels(
          tester,
          _FakeHost(null),
          environment: {'LANG': 'C.UTF-8'},
        );

        expect(labels(tester).first, '12/29/2026');
      });
    });
  });

  group('replaceIsoDays', () {
    String marked(DateTime day) => '<${day.month}/${day.day}>';

    test('writes each real ISO day as the format does', () {
      expect(
        replaceIsoDays('Due 2026-03-17, and 2026-12-01.', marked),
        'Due <3/17>, and <12/1>.',
      );
    });

    test('leaves a day that does not exist, a longer number and a link '
        'target alone', () {
      const text =
          '2026-02-30 2026-13-01 12026-03-17 2026-03-17-1 '
          '[the 2026-03-17 note](https://example.com/2026-03-17)';
      expect(
        replaceIsoDays(text, marked),
        '2026-02-30 2026-13-01 12026-03-17 2026-03-17-1 '
        '[the <3/17> note](https://example.com/2026-03-17)',
      );
    });

    test('leaves a date in any URL alone: a target with parentheses, an '
        'autolink, a bare one', () {
      const text =
          '[log](https://example.com/(wiki)/2026-03-17) '
          '<https://example.com/2026-03-17> '
          'https://example.com/2026-03-17 on 2026-03-17';
      expect(
        replaceIsoDays(text, marked),
        '[log](https://example.com/(wiki)/2026-03-17) '
        '<https://example.com/2026-03-17> '
        'https://example.com/2026-03-17 on <3/17>',
      );
    });
  });
}
