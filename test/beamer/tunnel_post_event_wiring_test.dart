import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/tunnel_post_event_wiring.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/events/service/post_event_maker.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/features/events/ui/widgets/post_event_sheet.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/events/post_event_fixtures.dart';
import '../features/relationships/helpers/check_in_speech_fakes.dart';
import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

class _MockMaker extends Mock implements PostEventMaker;

void main() {
  final post = nuukPost();
  late _MockMaker maker;
  late List<String> said;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(nuukPost());
  });

  setUp(() async {
    await setUpTestGetIt();
    maker = _MockMaker();
    said = [];
    when(() => maker.takeBack(any(), any())).thenAnswer((_) async {});
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester, {bool enabled = true}) async {
    final db = MockJournalDb();
    when(() => db.journalEntityById(post.meta.id))
        .thenAnswer((_) async => post);
    when(() => db.journalEntityById('gone')).thenAnswer((_) async => null);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              final events = ref.watch(tunnelPostEventsProvider);
              return Column(
                children: [
                  if (events == null) const Text('events are off'),
                  for (final id in [post.meta.id, 'gone']) ...[
                    TextButton(
                      onPressed: () => events!
                          .make(context, id)
                          .then((it) => said.add('made $it')),
                      child: Text('make $id'),
                    ),
                    TextButton(
                      onPressed: () => events!
                          .add(
                            context,
                            id,
                            (id: 'trip', title: 'Nuuk'),
                            onTakenBack: () => said.add('taken back'),
                          )
                          .then((it) => said.add('added $it')),
                      child: Text('add $id'),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        overrides: [
          tunnelPostEventsProvider.overrideWith(tunnelPostEventsFromEvents),
          configFlagProvider(
            enableEventsFlag,
          ).overrideWith((ref) => Stream.value(enabled)),
          journalDbProvider.overrideWithValue(db),
          postEventMakerProvider.overrideWithValue(maker),
          photoLibraryProvider.overrideWithValue(null),
          townOfPostProvider.overrideWith((ref, _) => 'Nuuk'),
          resolvedOutgoingLinkedEntriesProvider.overrideWith(
            (ref, _) => const <JournalEntity>[],
          ),
          audioRecorderControllerProvider.overrideWith(
            FakeAudioRecorderController.new,
          ),
        ],
      ),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('opens the sheet for the post, and nothing for one that is '
      'gone', (tester) async {
    await pump(tester);
    await tap(tester, 'make gone');
    expect(find.byType(PostEventForm), findsNothing);
    expect(said, ['made null']);
    await tap(tester, 'make nuuk-post');
    expect(
      tester.widget<PostEventForm>(find.byType(PostEventForm)).post,
      post,
    );
  });

  testWidgets('says what a post was added to, and takes it back', (
    tester,
  ) async {
    when(
      () => maker.add(any(), any()),
    ).thenAnswer((_) async => ['nuuk-post', 'own']);
    await pump(tester);
    await tap(tester, 'add nuuk-post');
    expect(said, ['added true']);
    expect(find.text('Added to Nuuk'), findsOneWidget);
    await tap(tester, 'Undo');
    verify(() => maker.takeBack('trip', ['nuuk-post', 'own'])).called(1);
    expect(said.last, 'taken back');
  });

  testWidgets('says so when it could not be added', (tester) async {
    await pump(tester);
    await tap(tester, 'add gone');
    expect(said, ['added false']);
    expect(find.text('The post could not be added'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    verifyNever(() => maker.add(any(), any()));
  });

  testWidgets('offers nothing while Events are off', (tester) async {
    await pump(tester, enabled: false);
    expect(find.text('events are off'), findsOneWidget);
  });
}
