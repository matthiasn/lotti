import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_timeline.dart';
import 'package:lotti/features/journal/ui/widgets/time_span_bar.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_video.dart';
import '../../../../test_data/transcript_corrections.dart';
import '../../../../test_utils/broken_image_provider.dart';
import '../../../../test_utils/ready_image_provider.dart';
import '../../../../widget_test_utils.dart';

/// An image whose frame arrives only when the test completes [frame].
class _PendingImageProvider extends ImageProvider<_PendingImageProvider> {
  const new(this.frame);

  final Completer<ImageInfo> frame;

  @override
  Future<_PendingImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_PendingImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    _PendingImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(frame.future);
}

/// An image whose successive loads — one per decode size — answer with
/// [frames] in order. Each is made when its load is asked for, so a failing
/// one is a rejection the image stream is already listening to.
class _SequencedImageProvider extends ImageProvider<_SequencedImageProvider> {
  new(this.frames);

  final List<Future<ImageInfo> Function()> frames;

  /// How many loads have been asked for.
  int loads = 0;

  @override
  Future<_SequencedImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_SequencedImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    _SequencedImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(frames[loads++]());
}

void main() {
  late ui.Image landscape;
  late ui.Image portrait;
  late ui.Image tiny;

  // Engine decodes never complete under a widget test's fake clock, so the
  // pictures are made once on the real event loop.
  setUpAll(() async {
    landscape = await createTestImage(width: 400, height: 300);
    portrait = await createTestImage(width: 300, height: 400);
    tiny = await createTestImage(width: 40, height: 30);
  });
  tearDownAll(() {
    landscape.dispose();
    portrait.dispose();
    tiny.dispose();
  });

  // A picture another test left in the cache would stand in for this one's.
  void clearImageCache() => PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  setUp(clearImageCache);
  tearDown(clearImageCache);

  Future<void> pumpTimeline(
    WidgetTester tester,
    List<EventTimelineEntry> entries, {
    ValueChanged<String>? onOpenEntry,
    ValueChanged<String>? onOpenPhoto,
    ValueChanged<String>? onUnlinkEntry,
    double width = 400,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: EventTimeline(
              entries: entries,
              onOpenEntry: onOpenEntry,
              onOpenPhoto: onOpenPhoto,
              onUnlinkEntry: onUnlinkEntry,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  List<DesignSystemTimelineRow> rows(WidgetTester tester) => tester
      .widgetList<DesignSystemTimelineRow>(find.byType(DesignSystemTimelineRow))
      .toList();

  IconData glyphOf(DesignSystemTimelineRow row) =>
      (row.leading as DesignSystemTimelineTile).icon;

  const note = EventTimelineEntry(
    timeLabel: '18:50',
    kind: EventTimelineKind.note,
    entryId: 'note-1',
    text: 'Pressure seals green.',
  );
  const photo = EventTimelineEntry(
    timeLabel: '19:05',
    kind: EventTimelineKind.photo,
    entryId: 'photo-1',
    text: 'The orbital habitat at dusk.',
    photos: [EventPhoto(BrokenImageProvider())],
  );
  const recording = EventTimelineEntry(
    timeLabel: '19:20',
    kind: EventTimelineKind.audio,
    entryId: 'audio-1',
    durationLabel: '0:42',
    text: 'Toast from the captain.',
  );
  const timeSpan = EventTimelineEntry(
    timeLabel: '19:30',
    kind: EventTimelineKind.timeRecording,
    entryId: 'time-1',
    endTimeLabel: '20:00',
    durationLabel: '30m',
    text: 'Loading the cargo pods.',
  );

  testWidgets('an imported post says where it is from, and what it '
      'says', (tester) async {
    await pumpTimeline(tester, [
      const EventTimelineEntry(
        timeLabel: '14:20',
        kind: EventTimelineKind.post,
        entryId: 'post-1',
        text: 'The whole harbour came out to wave.',
        post: SocialPostData(
          platform: SocialPlatform.instagram,
          title: "Pip wrote on Olive's timeline.",
        ),
      ),
    ]);
    expect(glyphOf(rows(tester).single), LottiIcons.chat);
    expect(find.textContaining('→ Olive'), findsOneWidget);
    expect(find.text('The whole harbour came out to wave.'), findsOneWidget);
  });

  testWidgets('a video shows its preview and caption, and opens on a tap', (
    tester,
  ) async {
    final opened = <String>[];
    getIt.registerSingleton<Directory>(Directory.systemTemp);
    addTearDown(() => getIt.unregister<Directory>());
    await pumpTimeline(tester, [
      EventTimelineEntry(
        timeLabel: '19:10',
        kind: EventTimelineKind.video,
        entryId: 'fjord',
        text: 'First ferry of the day.',
        video: testVideo('fjord'),
      ),
    ], onOpenEntry: opened.add);
    // Lets the file watcher's bounded poll run out: the file is not here.
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('19:10 · Video'), findsOneWidget);
    expect(find.text('First ferry of the day.'), findsOneWidget);
    await tester.tap(find.byType(VideoThumbnail));
    expect(opened, ['fjord']);
  });

  group('rows', () {
    testWidgets('each entry is a design-system timeline row naming its time '
        'and kind, with the kind as the glyph', (tester) async {
      await pumpTimeline(tester, [note, photo, recording, timeSpan]);

      final all = rows(tester);
      expect(all.map(glyphOf), [
        LottiIcons.note,
        LottiIcons.image,
        LottiIcons.mic,
        LottiIcons.timer,
      ]);
      expect(all.map((row) => row.semanticsLabel), [
        'Note, 18:50',
        'Photo, 19:05',
        'Voice note, 19:20, 0:42',
        'Time recording, 19:30',
      ]);
      expect(find.text('18:50 · Note'), findsOneWidget);
      expect(find.text('19:05 · Photo'), findsOneWidget);
      // The rail ends at the last row, and only there.
      expect(all.map((row) => row.last), [false, false, false, true]);
      // Every row sits in the one card, as a goal's day and a person's
      // section hold theirs.
      final card = find.byType(DesignSystemSectionCard);
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.byType(DesignSystemTimelineRow),
        ),
        findsNWidgets(4),
      );
    });

    testWidgets('a note reads as folded words', (tester) async {
      await pumpTimeline(tester, [note]);

      final words = tester.widget<FoldedWords>(find.byType(FoldedWords));
      expect(words.words, 'Pressure seals green.');
      expect(words.id, 'note-1');
    });

    testWidgets('an empty note is a row with no body', (tester) async {
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '18:50',
          kind: EventTimelineKind.note,
          entryId: 'note-1',
          text: '   ',
        ),
      ]);

      expect(rows(tester).single.body, isNull);
      expect(find.byType(FoldedWords), findsNothing);
    });

    testWidgets('a time recording shows its span and its words', (
      tester,
    ) async {
      await pumpTimeline(tester, [timeSpan]);

      final bar = tester.widget<TimeSpanBar>(find.byType(TimeSpanBar));
      expect(bar.startLabel, '19:30');
      expect(bar.endLabel, '20:00');
      expect(bar.durationLabel, '30m');
      expect(find.text('Loading the cargo pods.'), findsOneWidget);
    });

    testWidgets('a time recording without its span labels reads as a note', (
      tester,
    ) async {
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '19:30',
          kind: EventTimelineKind.timeRecording,
          entryId: 'time-1',
          text: 'Loading the cargo pods.',
        ),
      ]);

      expect(find.byType(TimeSpanBar), findsNothing);
      expect(glyphOf(rows(tester).single), LottiIcons.note);
      expect(find.text('19:30 · Note'), findsOneWidget);
      expect(find.text('Loading the cargo pods.'), findsOneWidget);
    });

    testWidgets('a recording leads with its summary, the transcript a '
        'Show more away — and no player', (tester) async {
      const transcript =
          'Toast from the captain. We skated until the sun went down behind '
          'the hill, Pip fell on the last lap and could not stop laughing, '
          'and Skua poured the cocoa from the thermos for everyone there.';
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '19:20',
          kind: EventTimelineKind.audio,
          entryId: 'audio-1',
          durationLabel: '0:42',
          text: transcript,
          summary: 'The captain toasts the skaters.',
        ),
      ]);

      final words = tester.widget<RecordingTranscript>(
        find.byType(RecordingTranscript),
      );
      expect(words.id, 'audio-1');
      expect(words.transcript, transcript);
      expect(words.summary, 'The captain toasts the skaters.');
      expect(find.text('The captain toasts the skaters.'), findsOneWidget);
      expect(find.textContaining('Pip fell'), findsNothing);
      expect(find.byIcon(LottiIcons.playCircled), findsNothing);

      await tester.tap(find.text('Show more'));
      await tester.pump();
      expect(find.textContaining('Pip fell'), findsOneWidget);
    });

    testWidgets('a memo asks about the words it may have misheard', (
      tester,
    ) async {
      await pumpTimeline(tester, [
        EventTimelineEntry(
          timeLabel: '19:20',
          kind: EventTimelineKind.audio,
          entryId: 'audio-1',
          text: correctedRecordingWords,
          recording: correctedRecording(),
        ),
      ]);

      expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);
    });

    testWidgets('an opened memo stays open when an earlier one is linked', (
      tester,
    ) async {
      const opened = EventTimelineEntry(
        timeLabel: '19:20',
        kind: EventTimelineKind.audio,
        entryId: 'audio-late',
        text: 'Pip fell on the last lap and could not stop laughing.',
        summary: 'Pip laughs on the ice.',
      );
      await pumpTimeline(tester, [opened]);
      await tester.tap(find.text('Show more'));
      await tester.pump();
      expect(find.textContaining('Pip fell'), findsOneWidget);

      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '18:00',
          kind: EventTimelineKind.audio,
          entryId: 'audio-early',
          text: 'Skua poured the cocoa from the thermos for everyone.',
          summary: 'Cocoa before skating.',
        ),
        opened,
      ]);

      // The opened words stay with their memo; the new one arrives folded.
      expect(find.textContaining('Pip fell'), findsOneWidget);
      expect(find.textContaining('Skua poured'), findsNothing);
      expect(find.text('Cocoa before skating.'), findsOneWidget);
    });

    testWidgets('two rows from one entry both render', (tester) async {
      await pumpTimeline(tester, [recording, recording]);

      expect(tester.takeException(), isNull);
      expect(find.text('Toast from the captain.'), findsNWidgets(2));
    });

    testWidgets('without a summary the transcript shows, folded', (
      tester,
    ) async {
      await pumpTimeline(tester, [recording]);

      final words = tester.widget<RecordingTranscript>(
        find.byType(RecordingTranscript),
      );
      expect(words.transcript, 'Toast from the captain.');
      expect(words.summary, isNull);
      expect(find.text('Toast from the captain.'), findsOneWidget);
    });

    testWidgets('a summary without a transcript is the words themselves', (
      tester,
    ) async {
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '19:20',
          kind: EventTimelineKind.audio,
          entryId: 'audio-1',
          summary: 'The captain toasts the skaters.',
        ),
      ]);

      expect(find.text('The captain toasts the skaters.'), findsOneWidget);
    });

    testWidgets("the recording's length rides on its meta line", (
      tester,
    ) async {
      await pumpTimeline(tester, [recording]);

      expect(find.text('19:20 · Voice note · 0:42'), findsOneWidget);
    });

    testWidgets('a recording without words has no transcript', (tester) async {
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '19:20',
          kind: EventTimelineKind.audio,
          entryId: 'audio-1',
        ),
      ]);

      expect(find.byType(RecordingTranscript), findsNothing);
      // Without a length the meta line names the time and the kind.
      expect(find.text('19:20 · Voice note'), findsOneWidget);
    });
  });

  group('photos', () {
    /// The rendered size of the first photo thumbnail.
    Size thumbnail(WidgetTester tester) =>
        tester.getSize(find.byType(EventTimelinePhotoThumbnail).first);

    EventTimelineEntry photoOf(ui.Image image, {String? text}) =>
        EventTimelineEntry(
          timeLabel: '19:05',
          kind: EventTimelineKind.photo,
          entryId: 'photo-1',
          text: text,
          photos: [EventPhoto(ReadyImageProvider(image))],
        );

    testWidgets('the photo sits in the footer, its caption beside it', (
      tester,
    ) async {
      await pumpTimeline(tester, [photo]);

      final row = rows(tester).single;
      expect(row.body, isNull);
      expect(row.footer, isNotNull);
      final picture = tester.getRect(find.byType(EventTimelinePhotoThumbnail));
      final caption = tester.getRect(
        find.text('The orbital habitat at dusk.'),
      );
      // To the right of the picture, starting at its top edge — not under it.
      expect(caption.left, greaterThan(picture.right));
      expect(caption.top, picture.top);
      final text = tester.widget<Text>(
        find.text('The orbital habitat at dusk.'),
      );
      expect(text.maxLines, 4);
      expect(text.overflow, TextOverflow.ellipsis);
      // The words' own tier — a task's transcripts and AI results — not a
      // bold italic headline.
      final context = tester.element(find.text('The orbital habitat at dusk.'));
      expect(text.style, FoldedWords.wordsStyle(context));
      expect(text.style?.fontStyle, isNot(FontStyle.italic));
      expect(
        text.style?.fontSize,
        context.designTokens.typography.styles.body.bodySmall.fontSize,
      );
    });

    testWidgets('a long caption wraps inside the row instead of overflowing', (
      tester,
    ) async {
      final words = List.filled(40, 'penguins').join(' ');
      await pumpTimeline(tester, [photoOf(landscape, text: words)], width: 320);

      expect(tester.takeException(), isNull);
      final caption = tester.getRect(find.text(words));
      final row = tester.getRect(find.byType(DesignSystemTimelineRow));
      expect(caption.right, lessThanOrEqualTo(row.right));
    });

    testWidgets('a photo without a caption is the picture alone', (
      tester,
    ) async {
      await pumpTimeline(tester, [photoOf(landscape)]);

      expect(find.byType(EventTimelinePhotoThumbnail), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DesignSystemTimelineRow),
          matching: find.byWidgetPredicate(
            (widget) => widget is Text && widget.maxLines == 4,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('a landscape photo is shown whole, wider than tall', (
      tester,
    ) async {
      await pumpTimeline(tester, [photoOf(landscape)], width: 1000);

      // 400×300 fitted into the 200 square: nothing cropped.
      expect(thumbnail(tester), const Size(200, 150));
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.fit, BoxFit.contain);
    });

    testWidgets('a portrait photo is shown whole, taller than wide', (
      tester,
    ) async {
      await pumpTimeline(tester, [photoOf(portrait)], width: 1000);

      expect(thumbnail(tester), const Size(150, 200));
    });

    testWidgets('a picture smaller than the thumbnail is not blown up', (
      tester,
    ) async {
      await pumpTimeline(tester, [photoOf(tiny)], width: 1000);

      expect(thumbnail(tester), const Size(40, 30));
    });

    testWidgets('the thumbnail follows the row width between its bounds', (
      tester,
    ) async {
      await pumpTimeline(tester, [photoOf(landscape)], width: 400);
      // The footer's own width: the row less its rail.
      final rowWidth = tester
          .getSize(
            find
                .ancestor(
                  of: find.byType(EventTimelinePhotoThumbnail),
                  matching: find.byType(LayoutBuilder),
                )
                .first,
          )
          .width;

      expect(
        thumbnail(tester).width,
        EventTimelinePhotoThumbnail.extentFor(rowWidth),
      );
      expect(thumbnail(tester).width, lessThan(200));
      expect(thumbnail(tester).width, greaterThan(112));
    });

    test('the extent is a share of the width, held between its bounds', () {
      expect(EventTimelinePhotoThumbnail.extentFor(400), 160);
      expect(EventTimelinePhotoThumbnail.extentFor(300), 120);
      expect(EventTimelinePhotoThumbnail.extentFor(100), 112);
      expect(EventTimelinePhotoThumbnail.extentFor(2000), 200);
    });

    test('the decode extent is the thumbnail in physical pixels, rounded up '
        'to the next step', () {
      // Never smaller than shown: 600 and 224 pixels round up, not down.
      expect(EventTimelinePhotoThumbnail.decodeExtentFor(200, 3), 640);
      expect(EventTimelinePhotoThumbnail.decodeExtentFor(112, 2), 256);
      // An exact multiple is kept; a fraction over it takes the next step.
      expect(EventTimelinePhotoThumbnail.decodeExtentFor(128, 1), 128);
      expect(EventTimelinePhotoThumbnail.decodeExtentFor(128.1, 1), 192);
      // Never zero, which a decode cannot be asked for.
      expect(EventTimelinePhotoThumbnail.decodeExtentFor(0, 3), 64);
    });

    test('rows a few pixels apart share one decode size', () {
      final sizes = {
        for (var width = 300.0; width < 320; width++)
          EventTimelinePhotoThumbnail.decodeExtentFor(
            EventTimelinePhotoThumbnail.extentFor(width),
            2,
          ),
      };
      expect(sizes, {256});
    });

    testWidgets('the picture is decoded no larger than its thumbnail, '
        "never at the photograph's own size", (tester) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetDevicePixelRatio);
      final source = ReadyImageProvider(landscape);
      await pumpTimeline(tester, [
        EventTimelineEntry(
          timeLabel: '19:05',
          kind: EventTimelineKind.photo,
          entryId: 'photo-1',
          photos: [EventPhoto(source)],
        ),
      ], width: 1000);

      final provider = tester.widget<Image>(find.byType(Image)).image;
      expect(provider, isA<ResizeImage>());
      final resized = provider as ResizeImage;
      expect(resized.imageProvider, same(source));
      // 200 logical pixels at 3x, stepped up, on both edges, keeping the
      // picture's shape.
      expect(resized.width, 640);
      expect(resized.height, 640);
      expect(resized.policy, ResizeImagePolicy.fit);
      expect(resized.allowUpscaling, isFalse);
    });

    testWidgets('forty photos are forty bounded decodes', (tester) async {
      // Tall enough for the whole, non-lazy timeline.
      tester.view
        ..physicalSize = const Size(800, 9000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTimeline(tester, [
        for (var i = 0; i < 40; i++)
          EventTimelineEntry(
            timeLabel: '19:${i.toString().padLeft(2, '0')}',
            kind: EventTimelineKind.photo,
            entryId: 'photo-$i',
            photos: [EventPhoto(ReadyImageProvider(landscape))],
          ),
      ]);

      final images = tester.widgetList<Image>(
        find.byType(Image, skipOffstage: false),
      );
      expect(images, hasLength(40));
      expect(
        images.every((image) {
          final provider = image.image;
          return provider is ResizeImage &&
              provider.width! <= 256 &&
              provider.height! <= 256;
        }),
        isTrue,
      );
    });

    testWidgets('a picture still loading holds a neutral landscape fill', (
      tester,
    ) async {
      final pending = Completer<ImageInfo>();
      await pumpTimeline(tester, [
        EventTimelineEntry(
          timeLabel: '19:05',
          kind: EventTimelineKind.photo,
          entryId: 'photo-1',
          photos: [EventPhoto(_PendingImageProvider(pending))],
        ),
      ], width: 1000);

      expect(thumbnail(tester), const Size(200, 150));
      final fill = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(EventTimelinePhotoThumbnail),
          matching: find.byType(ColoredBox),
        ),
      );
      final context = tester.element(find.byType(EventTimeline));
      expect(fill.color, context.designTokens.colors.background.level03);
      expect(find.byType(RawImage), findsNothing);

      // The frame arrives: the fill gives way to the picture, in place.
      pending.complete(ImageInfo(image: portrait.clone()));
      await tester.pump();
      await tester.pump();
      expect(find.byType(RawImage), findsOneWidget);
      expect(thumbnail(tester), const Size(150, 200));
    });

    testWidgets('a picture that fails to load leaves a neutral fill', (
      tester,
    ) async {
      await pumpTimeline(tester, [photo], width: 1000);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final fill = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(Image),
          matching: find.byType(ColoredBox),
        ),
      );
      final context = tester.element(find.byType(EventTimeline));
      expect(fill.color, context.designTokens.colors.background.level03);
      expect(thumbnail(tester), const Size(200, 150));
    });

    testWidgets('a decode at a new size keeps the shown picture until the '
        'next one has a frame', (tester) async {
      final second = Completer<ImageInfo>();
      final source = _SequencedImageProvider([
        () => SynchronousFuture(ImageInfo(image: landscape.clone())),
        () => second.future,
      ]);
      final entry = EventTimelineEntry(
        timeLabel: '19:05',
        kind: EventTimelineKind.photo,
        entryId: 'photo-1',
        photos: [EventPhoto(source)],
      );
      await pumpTimeline(tester, [entry]);
      final firstDecode =
          (tester.widget<Image>(find.byType(Image)).image as ResizeImage).width;
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);

      // A wider row: a larger thumbnail, so another decode — still pending.
      await pumpTimeline(tester, [entry], width: 1000);
      await tester.pump();
      final secondDecode =
          (tester.widget<Image>(find.byType(Image)).image as ResizeImage).width;
      expect(secondDecode, greaterThan(firstDecode!));
      expect(source.loads, 2);

      // The picture already shown is still painted; no fill took its place.
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
      expect(
        find.descendant(
          of: find.byType(EventTimelinePhotoThumbnail),
          matching: find.byType(ColoredBox),
        ),
        findsNothing,
      );

      // The new frame replaces it in place.
      second.complete(ImageInfo(image: portrait.clone()));
      await tester.pump();
      await tester.pump();
      expect(thumbnail(tester), const Size(150, 200));
    });

    testWidgets('a decode at a new size that fails keeps the picture '
        'already shown', (tester) async {
      final source = _SequencedImageProvider([
        () => SynchronousFuture(ImageInfo(image: landscape.clone())),
        () => Future<ImageInfo>.error('broken'),
      ]);
      final entry = EventTimelineEntry(
        timeLabel: '19:05',
        kind: EventTimelineKind.photo,
        entryId: 'photo-1',
        photos: [EventPhoto(source)],
      );
      await pumpTimeline(tester, [entry]);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);

      // A wider row asks for a larger decode, and that one fails.
      await pumpTimeline(tester, [entry], width: 1000);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(source.loads, 2);
      // Still the picture, at the size that decoded — not the fill.
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
      expect(
        find.descendant(
          of: find.byType(EventTimelinePhotoThumbnail),
          matching: find.byType(ColoredBox),
        ),
        findsNothing,
      );
      expect(thumbnail(tester), const Size(200, 150));
    });

    testWidgets("another photo taking a row's place starts from the fill, "
        'not from the picture that was there', (tester) async {
      final pending = Completer<ImageInfo>();
      EventTimelineEntry row(EventPhoto photo) => EventTimelineEntry(
        timeLabel: '19:05',
        kind: EventTimelineKind.photo,
        entryId: 'photo-1',
        photos: [photo],
      );
      await pumpTimeline(tester, [
        row(EventPhoto(ReadyImageProvider(landscape), id: 'first')),
      ]);
      expect(find.byType(RawImage), findsOneWidget);

      // The same row index now holds a different photo, still decoding.
      await pumpTimeline(tester, [
        row(EventPhoto(_PendingImageProvider(pending), id: 'second')),
      ]);

      expect(find.byType(RawImage), findsNothing);
      expect(
        find.descendant(
          of: find.byType(EventTimelinePhotoThumbnail),
          matching: find.byType(ColoredBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('one picture linked twice in a row still builds', (
      tester,
    ) async {
      final image = ReadyImageProvider(landscape);
      await pumpTimeline(tester, [
        EventTimelineEntry(
          timeLabel: '19:05',
          kind: EventTimelineKind.photo,
          entryId: 'photo-1',
          photos: [EventPhoto(image), EventPhoto(image)],
        ),
      ]);

      expect(tester.takeException(), isNull);
      expect(find.byType(EventTimelinePhotoThumbnail), findsNWidgets(2));
    });

    testWidgets('each photo of a row gets its own thumbnail, stacked', (
      tester,
    ) async {
      await pumpTimeline(tester, [
        EventTimelineEntry(
          timeLabel: '19:05',
          kind: EventTimelineKind.photo,
          entryId: 'photo-1',
          photos: [
            EventPhoto(ReadyImageProvider(landscape)),
            EventPhoto(ReadyImageProvider(portrait)),
          ],
        ),
      ]);

      final thumbnails = find.byType(EventTimelinePhotoThumbnail);
      expect(thumbnails, findsNWidgets(2));
      final first = tester.getRect(thumbnails.at(0));
      final second = tester.getRect(thumbnails.at(1));
      expect(second.top, greaterThan(first.bottom));
      expect(second.left, first.left);
    });
  });

  group('opening', () {
    testWidgets('a row with an entry opens it', (tester) async {
      final opened = <String>[];
      await pumpTimeline(tester, [note, photo], onOpenEntry: opened.add);

      await tester.tap(find.text('Pressure seals green.'));
      await tester.tap(find.text('19:05 · Photo'));

      expect(opened, ['note-1', 'photo-1']);
    });

    testWidgets('a row without an entry id is inert', (tester) async {
      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '18:50',
          kind: EventTimelineKind.note,
          text: 'Loose words.',
        ),
      ], onOpenEntry: (_) => fail('nothing to open'));

      expect(rows(tester).single.onTap, isNull);
    });

    testWidgets('a photo opens what it was seen as, the rest of its row '
        'still opens the entry', (tester) async {
      final opened = <String>[];
      final seen = <String>[];
      await pumpTimeline(
        tester,
        [photo],
        onOpenEntry: opened.add,
        onOpenPhoto: seen.add,
      );

      await tester.tap(find.byType(EventTimelinePhotoThumbnail));
      await tester.tap(find.text('The orbital habitat at dusk.'));
      expect(seen, ['photo-1', 'photo-1']);
      expect(opened, isEmpty);

      await tester.tap(find.text('19:05 · Photo'));
      expect(opened, ['photo-1']);
    });

    testWidgets("a photo's own target is announced as its analysis", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpTimeline(tester, [photo], onOpenPhoto: (_) {});

        expect(
          find.bySemanticsLabel(RegExp("Open the photo's analysis")),
          findsOneWidget,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('without a photo handler the photo is part of its row', (
      tester,
    ) async {
      final opened = <String>[];
      await pumpTimeline(tester, [photo], onOpenEntry: opened.add);

      await tester.tap(find.byType(EventTimelinePhotoThumbnail));

      expect(opened, ['photo-1']);
    });

    testWidgets('without a handler every row is inert', (tester) async {
      await pumpTimeline(tester, [note, photo]);

      expect(rows(tester).every((row) => row.onTap == null), isTrue);
    });
  });

  group('unlink menu', () {
    testWidgets("a row's triple-dot menu unlinks that entry, and only it", (
      tester,
    ) async {
      final unlinked = <String>[];
      await pumpTimeline(tester, [note, photo], onUnlinkEntry: unlinked.add);

      final triggers = find.byIcon(LottiIcons.moreVertical);
      expect(triggers, findsNWidgets(2));

      // The photo's row is the second.
      await tester.tap(triggers.last);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Unlink'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(unlinked, ['photo-1']);
    });

    testWidgets('without the callback, or for a row without an entry, there '
        'is no menu', (tester) async {
      await pumpTimeline(tester, [note, photo]);
      expect(find.byIcon(LottiIcons.moreVertical), findsNothing);

      await pumpTimeline(tester, [
        const EventTimelineEntry(
          timeLabel: '20:10',
          kind: EventTimelineKind.note,
          text: 'No entry behind this row.',
        ),
      ], onUnlinkEntry: (_) {});
      expect(find.byIcon(LottiIcons.moreVertical), findsNothing);
    });
  });
}
