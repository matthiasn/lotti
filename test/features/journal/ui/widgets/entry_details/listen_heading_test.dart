import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/listen_heading.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../../classes/listen_fixtures.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  testWidgets('has the song, who it is by, how long, and leads to Spotify', (
    tester,
  ) async {
    final launcher = MockUrlLauncher();
    final before = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = before);
    registerFallbackValue(const LaunchOptions());
    when(() => launcher.canLaunch(any())).thenAnswer((_) async => true);
    when(() => launcher.launchUrl(any(), any())).thenAnswer((_) async => true);

    await tester.pumpWidget(
      makeTestableWidget(
        ListenHeading(listenEntry()),
      ),
    );

    expect(find.text('Thin Ice'), findsOneWidget);
    expect(find.text('The Emperors · Shelf Life'), findsOneWidget);
    expect(find.text('Played for 03:20'), findsOneWidget);
    await tester.tap(find.text('Open in Spotify'));
    await tester.pump();
    verify(
      () => launcher.launchUrl(
        'https://open.spotify.com/track/4uLU6hMCjMI75M1A2tKUQC',
        any(),
      ),
    ).called(1);
  });

  testWidgets('has no button for what has no page there', (tester) async {
    await tester.pumpWidget(
      makeTestableWidget(
        ListenHeading(
          listenEntry(
            data: const ListenData(title: 'Home tape', uri: 'spotify:local:x'),
          ),
        ),
      ),
    );
    expect(find.text('Home tape'), findsOneWidget);
    expect(find.text('Open in Spotify'), findsNothing);
  });
}
