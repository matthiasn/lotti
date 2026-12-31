import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/features/events/ui/widgets/event_share_sheet.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../map/vector_tile_bytes.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../../widgets/map/map_test_utils.dart';
import '../event_share_fixtures.dart';

/// The sheet over a page, with files that are made and handed over at once.
class EventShareBench {
  new(this.tester);

  final WidgetTester tester;
  final logger = MockDomainLogger();
  final List<({EventShareFormat format, String title, List<String> photos})>
  made = [];
  final List<Rect?> origins = [];

  /// Whether whoever made the last file was told to stop.
  bool wasCancelled = false;

  /// Whoever acts on what the user says, and who gets it.
  final instructor = FakeEventShareInstructor();
  EventShareListeners listeners = (canAct: true, outside: ['Iceberg AI']);
  EventShareOutcome outcome = (isDone: true, name: 'Gala.pdf');

  /// Holds the making of the files until completed, or fails it.
  Completer<void>? hold;
  late ui.Image photo;

  Future<void> open({
    Size size = const Size(400, 900),
    EventShareSource? source,
    Future<Uint8List> Function(String url)? tiles,
    Future<ui.Image?> Function()? read,
    List<Override> overrides = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    photo = (await tester.runAsync(
      () => createTestImage(width: 30, height: 20, cache: false),
    ))!;
    addTearDown(photo.dispose);
    final outline = WorldOutline.decode(ByteData(64));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTilesOverride(
            tiles ?? (_) async => vectorTileBytes(const {}),
          ),
          worldOutlineProvider.overrideWith((ref) async => outline),
          domainLoggerProvider.overrideWithValue(logger),
          eventPhotoReaderProvider.overrideWithValue(
            (_, _) => read == null ? Future.syncValue(photo.clone()) : read(),
          ),
          eventShareInstructorProvider.overrideWithValue(instructor),
          eventShareListenersProvider.overrideWith((ref, _) async => listeners),
          ...overrides,
          eventShareFileProvider.overrideWithValue((
            pages, {
            required format,
            required title,
            required draw,
            onProgress,
            isCancelled,
          }) async {
            onProgress?.call(0.5);
            await hold?.future;
            wasCancelled = isCancelled!();
            made.add((format: format, title: title, photos: photosOn(pages)));
            return (name: '$title.pdf', bytes: Uint8List(1));
          }),
          eventShareHandoverProvider.overrideWithValue((file, {origin}) async {
            origins.add(origin);
            return outcome;
          }),
        ],
        child: makeTestableWidget2(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showEventShareSheet(
                  context: context,
                  eventId: 'gala',
                  source: source ?? shareSource,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          mediaQueryData: MediaQueryData(size: size),
        ),
      ),
    );
    await show();
  }

  Future<void> show() async {
    await tester.tap(find.text('open'));
    await settle();
  }

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle();
  }
}
