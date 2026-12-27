import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/util/image_export_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:photo_view/photo_view.dart';

import '../../../../helpers/fake_entry_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';

const _transparentPng = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

void _pressIconButton(WidgetTester tester, IconData icon) {
  final button = tester.widget<IconButton>(
    find.widgetWithIcon(IconButton, icon),
  );
  expect(button.onPressed, isNotNull);
  button.onPressed!();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory mockDocumentsDirectory;

  JournalImage buildJournalImage({
    String id = 'image-1',
    String imageFile = 'test.jpg',
    String imageDirectory = '/images/',
  }) {
    final now = DateTime(2025, 12, 31, 12);
    return JournalImage(
      meta: Metadata(
        id: id,
        createdAt: now,
        updatedAt: now,
        dateFrom: now,
        dateTo: now,
      ),
      data: ImageData(
        imageId: 'img-uuid-$id',
        imageFile: imageFile,
        imageDirectory: imageDirectory,
        capturedAt: now,
      ),
    );
  }

  String createInvalidImageFile(JournalImage image) {
    final fullPath = getFullImagePath(image);
    Directory(
      fullPath.substring(0, fullPath.lastIndexOf('/')),
    ).createSync(recursive: true);
    File(fullPath).writeAsBytesSync([0x00, 0x01, 0x02, 0x03]);
    return fullPath;
  }

  group('EntryImageWidget', () {
    setUp(() async {
      mockDocumentsDirectory = Directory.systemTemp.createTempSync(
        'entry_image_widget_test_',
      );
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<EditorStateService>(MockEditorStateService())
            ..registerSingleton<Directory>(mockDocumentsDirectory);
        },
      );
    });

    tearDown(() async {
      await tearDownTestGetIt();
      try {
        mockDocumentsDirectory.deleteSync(recursive: true);
      } catch (_) {
        // Ignore cleanup errors
      }
    });

    Widget makeSubject(JournalImage image) {
      return makeTestableWidget(
        EntryImageWidget(image),
        overrides: [createEntryControllerOverride(image)],
        mediaQueryData: phoneMediaQueryData.copyWith(devicePixelRatio: 3),
      );
    }

    testWidgets('paints only the photo: rounded like its card, capped at '
        '400 tall, with no letterbox fill behind it', (tester) async {
      final image = buildJournalImage();
      createInvalidImageFile(image);

      await tester.pumpWidget(makeSubject(image));
      await tester.pump();

      final subject = find.byType(EntryImageWidget);
      final clip = tester.widget<ClipRRect>(
        find.descendant(of: subject, matching: find.byType(ClipRRect)),
      );
      expect(
        clip.borderRadius,
        BorderRadius.circular(tester.element(subject).designTokens.radii.s),
      );
      expect(
        find.descendant(of: subject, matching: find.byType(ColoredBox)),
        findsNothing,
      );
      final cap = tester.widget<ConstrainedBox>(
        find.ancestor(
          of: find.byType(Image),
          matching: find.descendant(
            of: subject,
            matching: find.byType(ConstrainedBox),
          ),
        ),
      );
      expect(cap.constraints.maxHeight, 400);
      // The decode is capped to the same height, at the device pixel ratio.
      final resize =
          tester.widget<Image>(find.byType(Image)).image as ResizeImage;
      expect(resize.height, 1200);
    });

    testWidgets('a photo that is still to sync shows once it is there', (
      tester,
    ) async {
      final image = buildJournalImage();
      final file = File(getFullImagePath(image));
      State<StatefulWidget> shown() => tester.state(find.byType(Image));

      await tester.pumpWidget(makeSubject(image));
      final failed = shown();
      await tester.pump(const Duration(milliseconds: 150));
      expect(shown(), same(failed));

      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(_transparentPng);
      await tester.pump(const Duration(milliseconds: 150));

      // Only a new Image reads the file again.
      expect(shown(), isNot(same(failed)));
    });

    testWidgets('decodes via ResizeImage with a positive cacheHeight cap', (
      tester,
    ) async {
      final image = buildJournalImage();
      createInvalidImageFile(image);

      await tester.pumpWidget(makeSubject(image));
      await tester.pump();

      final imageWidget = tester.widget<Image>(find.byType(Image));
      expect(imageWidget.fit, BoxFit.contain);
      expect(imageWidget.errorBuilder, isNotNull);

      // Both axes are capped via ResizeImage so extreme aspect ratios —
      // e.g. panoramas — can't balloon along the unconstrained axis. Source
      // images can be up to 10000×10000 per image_utils.compressAndSave
      // limits. ResizeImagePolicy.fit keeps the source aspect ratio at
      // decode time so the displayed bitmap isn't squashed.
      expect(imageWidget.image, isA<ResizeImage>());
      final resize = imageWidget.image as ResizeImage;
      expect(resize.width, isNotNull);
      expect(resize.width, greaterThan(0));
      expect(resize.height, isNotNull);
      expect(resize.height, greaterThan(0));
      expect(resize.policy, ResizeImagePolicy.fit);
      expect(resize.imageProvider, isA<FileImage>());
    });

    testWidgets(
      'errorBuilder swaps the failed Image without tearing the tree',
      (tester) async {
        final image = buildJournalImage();
        createInvalidImageFile(image);

        await tester.pumpWidget(makeSubject(image));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        // Outer scaffolding (GestureDetector → Hero) must still
        // be in the tree even after the inner Image.file fails to decode the
        // invalid bytes.
        expect(find.byType(EntryImageWidget), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(EntryImageWidget),
            matching: find.byType(Hero),
          ),
          findsOneWidget,
        );
        final hero = tester.widget<Hero>(find.byType(Hero));
        expect(hero.tag, 'entry_img');
      },
    );

    testWidgets(
      'errorBuilder returns SizedBox.shrink and exercises cache eviction',
      (tester) async {
        final image = buildJournalImage();
        createInvalidImageFile(image);

        await tester.pumpWidget(makeSubject(image));
        await tester.pump();

        final imageWidget = tester.widget<Image>(find.byType(Image));
        final builder = imageWidget.errorBuilder!;
        final element = tester.element(find.byType(Image));
        final result = builder(element, Object(), StackTrace.current);

        expect(result, isA<SizedBox>());
        final shrink = result as SizedBox;
        expect(shrink.width, 0.0);
        expect(shrink.height, 0.0);
      },
    );

    testWidgets(
      'tapping the image pushes HeroPhotoViewRouteWrapper onto the navigator',
      (tester) async {
        final image = buildJournalImage();
        createInvalidImageFile(image);

        // Wrap in a fixed-size container so the GestureDetector has non-zero
        // area to receive the tap even though the inner Image collapses on
        // error.
        final subject = ProviderScope(
          overrides: [createEntryControllerOverride(image)],
          child: MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: resolveTestTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 390,
                height: 400,
                child: EntryImageWidget(image),
              ),
            ),
          ),
        );

        await tester.pumpWidget(subject);
        await tester.pump();

        // Before tap, only EntryImageWidget is in the tree.
        expect(find.byType(HeroPhotoViewRouteWrapper), findsNothing);

        await tester.ensureVisible(find.byType(GestureDetector).first);
        await tester.tap(find.byType(GestureDetector).first);
        // One pump to schedule the route push, one more to build the new route.
        await tester.pump();
        await tester.pump();

        // After navigation, HeroPhotoViewRouteWrapper should be rendered.
        expect(find.byType(HeroPhotoViewRouteWrapper), findsOneWidget);
        // The close icon from the wrapper should be visible.
        expect(find.byIcon(LottiIcons.close), findsWidgets);
      },
    );
  });

  group('ImageViewerPill', () {
    testWidgets('is inert without onTap so taps fall through, and tappable '
        'with it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        makeTestableWidget2(
          Column(
            children: [
              const ImageViewerPill(child: Text('inert')),
              ImageViewerPill(
                onTap: () => taps++,
                child: const Text('tappable'),
              ),
            ],
          ),
        ),
      );

      expect(
        find.ancestor(of: find.text('inert'), matching: find.byType(InkWell)),
        findsNothing,
      );
      await tester.tap(find.text('tappable'));
      expect(taps, 1);
    });

    testWidgets('honours the scrim opacity and padding it is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget2(
          const ImageViewerPill(
            alpha: 0.62,
            padding: EdgeInsets.all(2),
            child: Text('x'),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('x'), matching: find.byType(Material))
            .first,
      );
      expect(material.color!.a, closeTo(0.62, 0.01));
      final padding = tester.widget<Padding>(
        find.ancestor(of: find.text('x'), matching: find.byType(Padding)).first,
      );
      expect(padding.padding, const EdgeInsets.all(2));
    });
  });

  group('ImageViewerLabelButton', () {
    testWidgets('shows its glyph and word and fires when pressed', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        makeTestableWidget2(
          Center(
            child: ImageViewerLabelButton(
              label: 'Set cover',
              icon: LottiIcons.image,
              onPressed: () => presses++,
            ),
          ),
        ),
      );

      expect(find.text('Set cover'), findsOneWidget);
      expect(find.byIcon(LottiIcons.image), findsOneWidget);
      await tester.tap(find.text('Set cover'));
      expect(presses, 1);
    });

    testWidgets('without a handler it states rather than acts', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget2(
          const Center(
            child: ImageViewerLabelButton(
              label: 'Cover',
              icon: LottiIcons.confirmCircled,
              onPressed: null,
            ),
          ),
        ),
      );

      // No ink layer at all: the pill is a statement, not a disabled button,
      // and a tap on it falls through to the canvas.
      expect(
        find.ancestor(of: find.text('Cover'), matching: find.byType(InkWell)),
        findsNothing,
      );
      // Dimmed, so it reads as a state and not a disabled button.
      final text = tester.widget<Text>(find.text('Cover'));
      expect(text.style!.color, isNot(Colors.white));
    });
  });

  group('HeroPhotoViewRouteWrapper', () {
    late Directory tempDir;
    late File imageFile;
    late MockLoggingService mockLoggingService;

    setUp(() async {
      tempDir = Directory.systemTemp.createTempSync(
        'hero_photo_view_test_',
      );
      imageFile = File('${tempDir.path}/photo.png')
        ..writeAsBytesSync(_transparentPng);
      // The viewer logs a swallowed save failure through getIt; register a mock
      // so that path can be asserted without a real logging backend.
      mockLoggingService = MockLoggingService();
      await getIt.reset();
      getIt.registerSingleton<LoggingService>(mockLoggingService);
    });

    tearDown(() async {
      await getIt.reset();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Ignore cleanup errors.
      }
    });

    Widget buildWrapper({
      BoxDecoration? backgroundDecoration,
      ImageExporter? imageExporter,
      MediaQueryData? mediaQueryData,
      List<File>? gallery,
      DateTime? date,
      List<DateTime?>? galleryDates,
      int initialIndex = 0,
      ImageViewerAction? action,
    }) {
      return ProviderScope(
        child: MaterialApp(
          theme: resolveTestTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: LegacyMaterialBridge.wrapBuilder(
            mediaQueryData == null
                ? null
                : (context, child) => MediaQuery(
                    data: mediaQueryData,
                    child: child!,
                  ),
          ),
          home: HeroPhotoViewRouteWrapper(
            file: gallery == null ? imageFile : gallery[initialIndex],
            backgroundDecoration: backgroundDecoration,
            imageExporter: imageExporter,
            gallery: gallery,
            date: date,
            galleryDates: galleryDates,
            initialIndex: initialIndex,
            action: action,
          ),
        ),
      );
    }

    /// Three distinct real files so provider assertions can key on the path.
    List<File> writeGallery() => [
      for (var i = 0; i < 3; i++)
        File('${tempDir.path}/gallery_$i.png')
          ..writeAsBytesSync(_transparentPng),
    ];

    String shownPath(WidgetTester tester) {
      final photoView = tester.widget<PhotoView>(find.byType(PhotoView));
      return (photoView.imageProvider! as FileImage).file.path;
    }

    testWidgets(
      'renders PhotoView with download, close, and zoom controls',
      (tester) async {
        await tester.pumpWidget(buildWrapper());
        await tester.pump();

        // Scaffold body must be present.
        expect(find.byType(Scaffold), findsOneWidget);

        // PhotoView carries the hero tag for the shared-element transition.
        expect(find.byType(PhotoView), findsOneWidget);
        expect(
          tester.getRect(find.byType(PhotoView)),
          tester.getRect(find.byType(Scaffold)),
          reason: 'the image canvas should extend behind the overlay controls',
        );
        final photoView = tester.widget<PhotoView>(find.byType(PhotoView));
        expect(photoView.imageProvider, isA<FileImage>());
        expect(photoView.minScale, PhotoViewComputedScale.contained);
        expect(photoView.initialScale, PhotoViewComputedScale.contained);
        expect(photoView.maxScale, PhotoViewComputedScale.covered * 4);
        expect(photoView.strictScale, isTrue);
        expect(photoView.enableRotation, isFalse);
        expect(photoView.controller, isA<PhotoViewController>());
        expect(
          photoView.scaleStateController,
          isA<PhotoViewScaleStateController>(),
        );
        expect(
          photoView.heroAttributes?.tag,
          'entry_img',
        );

        expect(findMaterialTooltip('Download image'), findsOneWidget);
        expect(findMaterialTooltip('Close'), findsOneWidget);
        expect(findMaterialTooltip('Zoom In'), findsOneWidget);
        expect(findMaterialTooltip('Zoom Out'), findsOneWidget);
        expect(findMaterialTooltip('Actual Size'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);

        final zoomOutButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.remove),
        );
        expect(zoomOutButton.onPressed, isNull);
      },
    );

    testWidgets('shows the photo date AND time in the viewer overlay', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWrapper(date: DateTime(2026, 2, 3, 19, 8)),
      );
      await tester.pump();

      // Matched in two parts: intl separates the clock from AM/PM with a
      // narrow no-break space, so an exact literal misses for the wrong
      // reason.
      expect(find.textContaining('2/3/2026'), findsOneWidget);
      expect(
        find.textContaining('7:08'),
        findsOneWidget,
        reason: 'a photo is often the only record of when something happened',
      );
    });

    // Language and region are separate settings on every platform Lotti runs
    // on. An English app on a German phone showed "Feb 3, 2026 7:08 PM" for
    // a photo the phone itself would date 3.2.2026, 19:08.
    testWidgets('follows the phone, not the app language', (tester) async {
      await initializeDateFormatting('de_DE');
      tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      await tester.pumpWidget(
        buildWrapper(
          date: DateTime(2026, 2, 3, 19, 8),
          // What a 24-hour phone reports.
          mediaQueryData: const MediaQueryData(alwaysUse24HourFormat: true),
        ),
      );
      await tester.pump();

      expect(find.textContaining('3.2.2026'), findsOneWidget);
      expect(
        find.textContaining('19:08'),
        findsOneWidget,
        reason: 'the phone says 24 hours, so 7:08 PM is the wrong answer',
      );
    });

    testWidgets('single taps hide and restore all viewer chrome', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWrapper(date: DateTime(2026, 2, 3)),
      );
      await tester.pump();
      await tester.pump();

      final canvasPoint =
          tester.getCenter(find.byType(PhotoView)) - const Offset(100, 100);
      await tester.tapAt(canvasPoint);
      await tester.pump(const Duration(milliseconds: 600));
      expect(findMaterialTooltip('Download image'), findsNothing);
      expect(findMaterialTooltip('Close'), findsNothing);
      expect(find.textContaining('2/3/2026'), findsNothing);
      expect(findMaterialTooltip('Zoom In'), findsNothing);

      await tester.tapAt(canvasPoint);
      await tester.pump(const Duration(milliseconds: 600));
      expect(findMaterialTooltip('Download image'), findsOneWidget);
      expect(findMaterialTooltip('Close'), findsOneWidget);
      expect(find.textContaining('2/3/2026'), findsOneWidget);
      expect(findMaterialTooltip('Zoom In'), findsOneWidget);
    });

    testWidgets('a cancelled pointer does not toggle chrome and tap recovers', (
      tester,
    ) async {
      await tester.pumpWidget(buildWrapper());
      await tester.pump();

      final canvasPoint = tester.getCenter(find.byType(PhotoView));
      final gesture = await tester.createGesture();
      await gesture.down(canvasPoint);
      await gesture.cancel();
      await tester.pump(const Duration(milliseconds: 600));

      expect(findMaterialTooltip('Close'), findsOneWidget);

      await tester.tapAt(canvasPoint);
      await tester.pump(const Duration(milliseconds: 600));

      expect(findMaterialTooltip('Close'), findsNothing);
    });

    testWidgets('double tap zoom does not toggle viewer chrome', (
      tester,
    ) async {
      await tester.pumpWidget(buildWrapper());
      await tester.pump();

      final photo = find.byType(PhotoView);
      await tester.tap(photo);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(photo);
      await tester.pump(const Duration(milliseconds: 350));

      expect(findMaterialTooltip('Close'), findsOneWidget);
      expect(findMaterialTooltip('Zoom In'), findsOneWidget);
    });

    testWidgets('two-finger gesture keeps photo gestures and chrome active', (
      tester,
    ) async {
      await tester.pumpWidget(buildWrapper());
      await tester.pump();
      await tester.pump();
      expect(find.text('100%'), findsOneWidget);

      final center = tester.getCenter(find.byType(PhotoView));
      final first = await tester.createGesture(pointer: 1);
      final second = await tester.createGesture(pointer: 2);
      await first.down(center - const Offset(20, 0));
      await second.down(center + const Offset(20, 0));
      await tester.pump();
      await first.moveTo(center - const Offset(80, 0));
      await second.moveTo(center + const Offset(80, 0));
      await tester.pump();
      await first.up();
      await second.up();
      await tester.pump(const Duration(milliseconds: 600));

      expect(findMaterialTooltip('Close'), findsOneWidget);
      final photoView = tester.widget<PhotoView>(find.byType(PhotoView));
      expect(photoView.disableGestures, isNot(isTrue));
      expect(photoView.enableRotation, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps top controls inside the landscape right safe area', (
      tester,
    ) async {
      const landscapeSize = Size(844, 390);
      const rightInset = 44.0;
      const withoutInset = MediaQueryData(size: landscapeSize);
      const withInset = MediaQueryData(
        size: landscapeSize,
        padding: EdgeInsets.only(right: rightInset),
      );

      await tester.pumpWidget(buildWrapper(mediaQueryData: withoutInset));
      await tester.pump();
      final controls = find.ancestor(
        of: findMaterialTooltip('Download image'),
        matching: find.byType(Row),
      );
      final rightWithoutInset = tester.getTopRight(controls).dx;

      await tester.pumpWidget(buildWrapper(mediaQueryData: withInset));
      await tester.pump();
      final rightWithInset = tester.getTopRight(controls).dx;

      expect(rightWithInset, rightWithoutInset - rightInset);
    });

    testWidgets(
      'allows landscape while mounted and restores portrait on dispose',
      (tester) async {
        final originalIsMobile = platform.isMobile;
        final originalIsIOS = platform.isIOS;
        platform.isMobile = true;
        platform.isIOS = true;
        addTearDown(() {
          platform.isMobile = originalIsMobile;
          platform.isIOS = originalIsIOS;
        });

        final orientationCalls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'SystemChrome.setPreferredOrientations') {
                orientationCalls.add(call);
              }
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        await tester.pumpWidget(buildWrapper());
        await tester.pump();

        expect(
          orientationCalls.map((call) => call.arguments),
          [
            [
              'DeviceOrientation.portraitUp',
              'DeviceOrientation.landscapeLeft',
              'DeviceOrientation.landscapeRight',
            ],
          ],
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        expect(orientationCalls.last.arguments, [
          'DeviceOrientation.portraitUp',
        ]);
      },
    );

    testWidgets(
      'passes backgroundDecoration to PhotoView when provided',
      (tester) async {
        const decoration = BoxDecoration(color: Colors.red);
        await tester.pumpWidget(buildWrapper(backgroundDecoration: decoration));
        await tester.pump();

        final photoView = tester.widget<PhotoView>(find.byType(PhotoView));
        expect(photoView.backgroundDecoration, decoration);
      },
    );

    testWidgets(
      'close button pops the route when tapped',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        // Push HeroPhotoViewRouteWrapper so there is a route beneath it to
        // pop back to.
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  return Scaffold(
                    body: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HeroPhotoViewRouteWrapper(
                              file: imageFile,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open'),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        // Push the wrapper route.
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump();

        // Wrapper is visible.
        expect(find.byType(HeroPhotoViewRouteWrapper), findsOneWidget);

        _pressIconButton(tester, LottiIcons.close);
        await tester.pump();
        await tester.pump();

        // The wrapper route has been popped.
        expect(find.byType(HeroPhotoViewRouteWrapper), findsNothing);
        // We're back on the home screen.
        expect(find.text('Open'), findsOneWidget);
      },
    );

    testWidgets(
      'escape key pops the route',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  return Scaffold(
                    body: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).push(
                          PageRouteBuilder<void>(
                            opaque: false,
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    HeroPhotoViewRouteWrapper(
                                      file: imageFile,
                                    ),
                          ),
                        );
                      },
                      child: const Text('Open'),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump();
        expect(find.byType(HeroPhotoViewRouteWrapper), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();

        expect(find.byType(HeroPhotoViewRouteWrapper), findsNothing);
        expect(find.text('Open'), findsOneWidget);
      },
    );

    testWidgets(
      'zoom controls update the visible scale and reset to actual size',
      (tester) async {
        await tester.pumpWidget(buildWrapper());
        await tester.pump();

        expect(find.text('100%'), findsOneWidget);

        _pressIconButton(tester, LottiIcons.add);
        await tester.pump();
        expect(find.text('125%'), findsOneWidget);

        _pressIconButton(tester, LottiIcons.remove);
        await tester.pump();
        expect(find.text('100%'), findsOneWidget);

        _pressIconButton(tester, LottiIcons.add);
        await tester.pump();
        expect(find.text('125%'), findsOneWidget);

        await tester.tap(find.text('125%'));
        await tester.pump();
        expect(find.text('100%'), findsOneWidget);
      },
    );

    testWidgets(
      'layout size changes reset the cached minimum zoom scale',
      (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildWrapper());
        await tester.pump();

        _pressIconButton(tester, LottiIcons.add);
        await tester.pump();
        expect(find.text('125%'), findsOneWidget);
        var zoomOutButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.remove),
        );
        expect(zoomOutButton.onPressed, isNotNull);

        tester.view.physicalSize = const Size(900, 1200);
        await tester.pump();

        zoomOutButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.remove),
        );
        expect(zoomOutButton.onPressed, isNull);
      },
    );

    testWidgets(
      'download button echoes the saved file name after a desktop save',
      (tester) async {
        File? savedFile;
        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (file) async {
              savedFile = file;
              return const ImageExportResult.savedToFile('photo 3.png');
            },
          ),
        );
        await tester.pump();

        _pressIconButton(tester, LottiIcons.download);
        await tester.pump();
        await tester.pump();

        // The original file is handed to the exporter untouched.
        expect(savedFile?.path, imageFile.path);
        expect(find.text('Saved photo 3.png'), findsOneWidget);
      },
    );

    testWidgets(
      'download button confirms a photo-library save on mobile',
      (tester) async {
        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (_) async =>
                const ImageExportResult.savedToGallery(),
          ),
        );
        await tester.pump();

        _pressIconButton(tester, LottiIcons.download);
        await tester.pump();
        await tester.pump();

        expect(find.text('Saved to Photos'), findsOneWidget);
      },
    );

    testWidgets(
      'download button surfaces a permission-denied message',
      (tester) async {
        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (_) async =>
                const ImageExportResult.permissionDenied(),
          ),
        );
        await tester.pump();

        _pressIconButton(tester, LottiIcons.download);
        await tester.pump();
        await tester.pump();

        expect(
          find.text('Photo access denied — enable it in Settings'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'download button stays silent and re-enables when the save is cancelled',
      (tester) async {
        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (_) async => const ImageExportResult.cancelled(),
          ),
        );
        await tester.pump();

        _pressIconButton(tester, LottiIcons.download);
        await tester.pump();
        await tester.pump();

        // A dismissed save panel is not an error: no feedback, button ready.
        expect(find.byType(SnackBar), findsNothing);
        expect(find.byIcon(LottiIcons.pending), findsNothing);
        final downloadButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.download),
        );
        expect(downloadButton.onPressed, isNotNull);
      },
    );

    testWidgets(
      'download button disables while saving and ignores duplicate taps',
      (tester) async {
        final completer = Completer<ImageExportResult>();
        var calls = 0;

        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (_) {
              calls++;
              return completer.future;
            },
          ),
        );
        await tester.pump();

        final downloadButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.download),
        );
        expect(downloadButton.onPressed, isNotNull);
        // Two taps in the same frame: the second must be ignored while saving.
        downloadButton.onPressed!();
        downloadButton.onPressed!();
        await tester.pump();

        expect(calls, 1);
        expect(findMaterialTooltip('Saving image'), findsOneWidget);
        final savingButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, LottiIcons.pending),
        );
        expect(savingButton.onPressed, isNull);

        completer.complete(const ImageExportResult.savedToFile('photo.png'));
        await tester.pump();
        await tester.pump();

        expect(calls, 1);
        expect(find.text('Saved photo.png'), findsOneWidget);
      },
    );

    testWidgets(
      'download button reports failure and logs when the exporter throws',
      (tester) async {
        await tester.pumpWidget(
          buildWrapper(
            imageExporter: (_) async =>
                throw const FileSystemException('save failed'),
          ),
        );
        await tester.pump();

        _pressIconButton(tester, LottiIcons.download);
        await tester.pump();
        await tester.pump();

        expect(find.text('Could not save image'), findsOneWidget);
        verify(
          () => mockLoggingService.captureException(
            any<dynamic>(),
            domain: 'entry_image_widget',
            subDomain: 'downloadImage',
            stackTrace: any<dynamic>(named: 'stackTrace'),
            level: any(named: 'level'),
            type: any(named: 'type'),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'FileImage is constructed from the provided file',
      (tester) async {
        await tester.pumpWidget(buildWrapper());
        await tester.pump();

        final photoView = tester.widget<PhotoView>(find.byType(PhotoView));
        final fileImage = photoView.imageProvider! as FileImage;
        expect(fileImage.file.path, imageFile.path);
      },
    );

    group('gallery navigation', () {
      testWidgets(
        'a single image shows no chevrons and no position counter',
        (tester) async {
          await tester.pumpWidget(buildWrapper());
          await tester.pump();

          expect(findMaterialTooltip('Previous image'), findsNothing);
          expect(findMaterialTooltip('Next image'), findsNothing);
          expect(find.text('1 / 1'), findsNothing);
        },
      );

      testWidgets(
        'chevron buttons walk the gallery, clamp at the ends, and update '
        'the shown image + counter',
        (tester) async {
          final gallery = writeGallery();
          await tester.pumpWidget(buildWrapper(gallery: gallery));
          await tester.pump();

          expect(find.text('1 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[0].path);
          // At the first image the previous chevron is disabled.
          final prevAtStart = tester.widget<IconButton>(
            find.widgetWithIcon(IconButton, LottiIcons.chevronLeft),
          );
          expect(prevAtStart.onPressed, isNull);

          _pressIconButton(tester, LottiIcons.chevronRight);
          await tester.pump();
          expect(find.text('2 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[1].path);

          _pressIconButton(tester, LottiIcons.chevronRight);
          await tester.pump();
          expect(find.text('3 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[2].path);
          // At the last image the next chevron is disabled.
          final nextAtEnd = tester.widget<IconButton>(
            find.widgetWithIcon(IconButton, LottiIcons.chevronRight),
          );
          expect(nextAtEnd.onPressed, isNull);

          _pressIconButton(tester, LottiIcons.chevronLeft);
          await tester.pump();
          expect(find.text('2 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[1].path);
        },
      );

      testWidgets('gallery navigation updates the displayed photo date', (
        tester,
      ) async {
        final gallery = writeGallery();
        await tester.pumpWidget(
          buildWrapper(
            gallery: gallery,
            galleryDates: [
              DateTime(2026),
              DateTime(2026, 2),
              DateTime(2026, 3),
            ],
          ),
        );
        await tester.pump();

        expect(find.textContaining('1/1/2026'), findsOneWidget);
        _pressIconButton(tester, LottiIcons.chevronRight);
        await tester.pump();
        expect(find.textContaining('2/1/2026'), findsOneWidget);
      });

      testWidgets(
        'left/right arrow keys navigate and ignore presses beyond the ends',
        (tester) async {
          final gallery = writeGallery();
          await tester.pumpWidget(buildWrapper(gallery: gallery));
          await tester.pump();

          // Beyond the start: no-op, not an exception.
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump();
          expect(find.text('1 / 3'), findsOneWidget);

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          expect(find.text('2 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[1].path);

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          // Beyond the end: clamped.
          expect(find.text('3 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[2].path);

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump();
          expect(find.text('2 / 3'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'opens at initialIndex and only the initial image carries the hero',
        (tester) async {
          final gallery = writeGallery();
          await tester.pumpWidget(
            buildWrapper(gallery: gallery, initialIndex: 1),
          );
          await tester.pump();

          expect(find.text('2 / 3'), findsOneWidget);
          expect(shownPath(tester), gallery[1].path);
          expect(
            tester.widget<PhotoView>(find.byType(PhotoView)).heroAttributes,
            isNotNull,
          );

          // Navigating away must drop the hero: a pop would otherwise fly
          // the wrong image back to the tile the viewer was opened from.
          _pressIconButton(tester, LottiIcons.chevronRight);
          await tester.pump();
          expect(
            tester.widget<PhotoView>(find.byType(PhotoView)).heroAttributes,
            isNull,
          );

          // Returning to the initial image restores it.
          _pressIconButton(tester, LottiIcons.chevronLeft);
          await tester.pump();
          expect(
            tester.widget<PhotoView>(find.byType(PhotoView)).heroAttributes,
            isNotNull,
          );
        },
      );

      testWidgets(
        'download saves the image currently shown, not the opening one',
        (tester) async {
          final gallery = writeGallery();
          final exported = <String>[];
          await tester.pumpWidget(
            buildWrapper(
              gallery: gallery,
              imageExporter: (file) async {
                exported.add(file.path);
                return const ImageExportResult.savedToFile('photo.png');
              },
            ),
          );
          await tester.pump();

          _pressIconButton(tester, LottiIcons.chevronRight);
          await tester.pump();
          _pressIconButton(tester, LottiIcons.download);
          await tester.pump();
          await tester.pump();

          expect(exported, [gallery[1].path]);
        },
      );
    });

    testWidgets(
      "an opening surface's action stands beside Download and fires; "
      "without one the chrome is the viewer's own",
      (tester) async {
        var pressed = 0;
        await tester.pumpWidget(buildWrapper());
        await tester.pump();
        expect(find.byType(ImageViewerLabelButton), findsNothing);

        await tester.pumpWidget(
          buildWrapper(
            action: ImageViewerAction(
              label: 'Add to task',
              icon: LottiIcons.image,
              onPressed: () => pressed++,
            ),
          ),
        );
        await tester.pump();

        final action = find.widgetWithText(
          ImageViewerLabelButton,
          'Add to task',
        );
        expect(action, findsOneWidget);
        expect(
          tester.getTopLeft(action).dx,
          lessThan(tester.getTopLeft(find.byIcon(LottiIcons.download)).dx),
        );
        await tester.tap(action);
        expect(pressed, 1);
      },
    );
  });
}
