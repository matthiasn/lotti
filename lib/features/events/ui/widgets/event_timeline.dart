import 'dart:math' as math;

import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/captions/ds_tiered_text.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/journal/ui/widgets/recording_corrections.dart';
import 'package:lotti/features/journal/ui/widgets/time_span_bar.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:lotti/widgets/transcript/transcript_status.dart';
import 'package:material_ui/material_ui.dart';

/// The event's timeline: what was linked to it — photos, notes, recordings,
/// recorded time — oldest first, one [DesignSystemTimelineRow] each, held
/// in one [DesignSystemSectionCard].
///
/// The same row and card the goal and person timelines hang on their rails,
/// so an event's history reads like theirs: a neutral tile naming the kind, a
/// `time · kind` meta line, the words at a reading measure, and the row
/// itself as the door to its entry. What stays the event's own is the photo:
/// a photo row carries the whole picture as a thumbnail in its footer, with
/// its one-line caption beside it, because an event's timeline is
/// photo-led where a person's is mostly words.
///
/// Rows open their source entry through [onOpenEntry]; with it null, or for
/// a row without an entry id, the row is inert. A photo's thumbnail and
/// caption are their own target when [onOpenPhoto] is set: they open what
/// the photo was seen as — its full analysis — while the rest of the row
/// still opens the entry.
///
/// With [onUnlinkEntry] set, each row with an entry id ends in a
/// triple-dot menu whose one row, *Unlink*, takes the entry off the event —
/// for the wrong photo added — leaving the entry itself as it was.
class EventTimeline extends StatelessWidget {
  const new({
    required this.entries,
    this.onOpenEntry,
    this.onOpenPhoto,
    this.onUnlinkEntry,
    super.key,
  });

  final List<EventTimelineEntry> entries;

  /// Opens a row's source entry (receives the entry id).
  final ValueChanged<String>? onOpenEntry;

  /// Opens a photo's analysis (receives the image's entry id).
  final ValueChanged<String>? onOpenPhoto;

  /// Takes a row's entry off the event (receives the entry id).
  final ValueChanged<String>? onUnlinkEntry;

  @override
  Widget build(BuildContext context) {
    // Entry ids key the rows; one seen twice falls back to its position, so a
    // repeated link cannot break the build with a duplicate key.
    final seen = <String>{};
    // A step1 on top evens the rows' own step2 above and step3 below, so the
    // first tile sits as far from the card's edge as the last row's end.
    return DesignSystemSectionCard(
      padding: EdgeInsets.only(top: context.designTokens.spacing.step1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, entry) in entries.indexed)
            _EventTimelineRow(
              // By entry, so a row's state (an opened *Show more*) stays with
              // its entry when an earlier one is linked or unlinked.
              key: ValueKey(
                'event-timeline-row-'
                '${switch (entry.entryId) {
                  final id? when seen.add(id) => id,
                  _ => 'at-$index',
                }}',
              ),
              entry: entry,
              last: index == entries.length - 1,
              onOpenEntry: onOpenEntry,
              onOpenPhoto: onOpenPhoto,
              onUnlinkEntry: onUnlinkEntry,
            ),
        ],
      ),
    );
  }
}

class _EventTimelineRow extends StatelessWidget {
  const new({
    required this.entry,
    required this.last,
    required this.onOpenEntry,
    required this.onOpenPhoto,
    required this.onUnlinkEntry,
    super.key,
  });

  final EventTimelineEntry entry;
  final bool last;
  final ValueChanged<String>? onOpenEntry;
  final ValueChanged<String>? onOpenPhoto;
  final ValueChanged<String>? onUnlinkEntry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final text = entry.text?.trim();
    final words = text == null || text.isEmpty ? null : text;
    final id = entry.entryId ?? entry.timeLabel;
    final span = _spanOf(entry);

    final (IconData icon, String kind) = switch (entry.kind) {
      EventTimelineKind.photo => (
        LottiIcons.image,
        messages.eventsTimelinePhoto,
      ),
      EventTimelineKind.video => (
        LottiIcons.video,
        messages.entryTypeLabelJournalVideo,
      ),
      EventTimelineKind.note => (LottiIcons.note, messages.eventsTimelineNote),
      // A recording without a well-formed span reads as the note it is.
      EventTimelineKind.timeRecording when span == null => (
        LottiIcons.note,
        messages.eventsTimelineNote,
      ),
      EventTimelineKind.timeRecording => (
        LottiIcons.timer,
        messages.eventsTimelineTimeRecording,
      ),
      EventTimelineKind.audio => (LottiIcons.mic, messages.eventsVoiceNote),
      EventTimelineKind.post => (
        LottiIcons.chat,
        entry.post!.whereabouts(messages),
      ),
    };

    final body = switch (entry.kind) {
      EventTimelineKind.photo => null,
      EventTimelineKind.video ||
      EventTimelineKind.note ||
      EventTimelineKind.post =>
        words == null ? null : FoldedWords(id: id, words: words),
      EventTimelineKind.timeRecording => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ?span,
          if (words != null) ...[
            if (span != null) SizedBox(height: tokens.spacing.step2),
            FoldedWords(id: id, words: words),
          ],
        ],
      ),
      // What was said, not the recording: its summary leads, the whole
      // transcript a *Show more* away; the row opens the entry to play it.
      EventTimelineKind.audio =>
        words == null && entry.summary == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RecordingTranscript(
                    id: id,
                    status: TranscriptStatus.heard,
                    transcript: words ?? entry.summary,
                    summary: words == null ? null : entry.summary,
                  ),
                  if (entry.recording case final recording?)
                    RecordingCorrections(recording),
                ],
              ),
    };

    final entryId = entry.entryId;
    final openPhoto = onOpenPhoto;
    final footer = switch (entry.video) {
      final video? => Align(
        alignment: AlignmentDirectional.centerStart,
        // As large as a photo's.
        child: LayoutBuilder(
          builder: (_, constraints) => VideoThumbnail(
            video,
            size: EventTimelinePhotoThumbnail.extentFor(constraints.maxWidth),
            aspectRatio: 16 / 9,
          ),
        ),
      ),
      _ when entry.kind == EventTimelineKind.photo => _PhotoFooter(
        photos: entry.photos,
        caption: words,
        onTap: openPhoto == null || entryId == null
            ? null
            : () => openPhoto(entryId),
      ),
      _ => null,
    };

    final open = onOpenEntry;
    final unlink = onUnlinkEntry;
    // A voice memo's length rides on its meta line, where a player showed it.
    final length = entry.kind == EventTimelineKind.audio
        ? entry.durationLabel
        : null;
    return DesignSystemTimelineRow(
      leading: DesignSystemTimelineTile(icon: icon),
      meta: DsTieredText(
        tiers: [
          [entry.timeLabel, kind, ?length].join(' · '),
        ],
        style: tokens.typography.styles.others.caption.copyWith(
          fontFeatures: dateFigureFontFeatures,
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
      semanticsLabel: [kind, entry.timeLabel, ?length].join(', '),
      body: body,
      footer: footer,
      trailing: unlink == null || entryId == null
          ? null
          : AgentSurfaceMenuButton(
              semanticsLabel: messages.entryActions,
              items: [
                DesignSystemContextMenuItem(
                  icon: LottiIcons.linkOff,
                  label: messages.journalUnlinkHint,
                  onTap: () => unlink(entryId),
                ),
              ],
              triggerBuilder: (context, open) => DesignSystemIconAction(
                icon: LottiIcons.moreVertical,
                tooltip: messages.entryActions,
                onPressed: open,
              ),
            ),
      onTap: open == null || entryId == null ? null : () => open(entryId),
      last: last,
    );
  }

  /// The span bar of a well-formed time recording, or null when the
  /// recording lacks its end or duration label.
  static Widget? _spanOf(EventTimelineEntry entry) {
    if (entry.kind != EventTimelineKind.timeRecording) return null;
    final end = entry.endTimeLabel;
    final duration = entry.durationLabel;
    if (end == null || end.isEmpty || duration == null || duration.isEmpty) {
      return null;
    }
    return TimeSpanBar(
      startLabel: entry.startTimeLabel ?? entry.timeLabel,
      endLabel: end,
      durationLabel: duration,
    );
  }
}

/// A photo row's footer: each picture as an uncropped thumbnail, and beside
/// it the photo's caption in [FoldedWords.wordsStyle]. With [onTap] the two are one target of
/// their own, announced as the photo's analysis.
class _PhotoFooter extends StatelessWidget {
  const new({
    required this.photos,
    required this.caption,
    this.onTap,
  });

  final List<EventPhoto> photos;
  final String? caption;
  final VoidCallback? onTap;

  /// Lines the caption may take beside its thumbnail before it is cut.
  static const int _captionLines = 4;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final content = _content(context);
    final tap = onTap;
    if (tap == null) return content;
    return Semantics(
      container: true,
      button: true,
      label: context.messages.eventsPhotoAnalysisOpen,
      child: DsQuietInk(
        onTap: tap,
        focusRing: true,
        borderRadius: BorderRadius.circular(tokens.radii.m),
        builder: (context, _) => content,
      ),
    );
  }

  Widget _content(BuildContext context) {
    final tokens = context.designTokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = EventTimelinePhotoThumbnail.extentFor(
          constraints.maxWidth,
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, photo) in photos.indexed) ...[
                  if (index > 0) SizedBox(height: tokens.spacing.step2),
                  EventTimelinePhotoThumbnail(
                    // By the photo, not only its place: rows are keyed by
                    // index, so a photo linked ahead of this one would
                    // otherwise inherit this thumbnail's state and show the
                    // old picture until its own had decoded.
                    key: ValueKey((index, photo.id ?? photo.image)),
                    photo: photo,
                    extent: extent,
                  ),
                ],
              ],
            ),
            if (caption case final text?) ...[
              SizedBox(width: tokens.spacing.step4),
              Expanded(
                child: Text(
                  text,
                  maxLines: _captionLines,
                  overflow: TextOverflow.ellipsis,
                  // The words' own tier, as a recording's transcript and an
                  // AI result wear it on a task.
                  style: FoldedWords.wordsStyle(context),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// One photo on the event's timeline as an uncropped thumbnail.
///
/// The whole picture fits a square of [extent] logical pixels, so a landscape
/// photo is [extent] wide and shorter, and a portrait one [extent] tall and
/// narrower. Until the picture has a frame, and when it fails to load, a
/// neutral landscape-shaped fill stands in its place.
///
/// The picture is decoded no larger than that square at the device's pixel
/// ratio. An event's timeline is not lazy, so every photo linked to it is
/// decoded at once: at camera resolution, forty of them held close to two
/// gigabytes of pixels and the phone killed the app.
///
/// Once a picture has been shown it stays: a decode at another size — the
/// row resized across a [decodeStep], the screen's pixel ratio changed —
/// keeps the frame on screen until its replacement has one, and keeps the
/// picture at its last size if that decode fails.
class EventTimelinePhotoThumbnail extends StatefulWidget {
  const new({required this.photo, required this.extent, super.key});

  final EventPhoto photo;

  /// Longest edge of the thumbnail, in logical pixels.
  final double extent;

  /// Share of the row's width the thumbnail's longest edge takes…
  static const double widthShare = 0.4;

  /// …held between this on a narrow column…
  static const double minExtent = 112;

  /// …and this on a wide one.
  static const double maxExtent = 200;

  /// Height over width of the fill that stands in for a missing picture.
  static const double placeholderAspect = 0.75;

  /// Decode sizes move in steps of this many physical pixels, so a row
  /// resized by the pixel — a desktop window dragged narrower — decodes its
  /// photos again once per step rather than on every frame of the drag.
  static const int decodeStep = 64;

  /// The thumbnail's longest edge for a row [width] wide.
  static double extentFor(double width) =>
      (width * widthShare).clamp(minExtent, maxExtent);

  /// Physical pixels a thumbnail of [extent] is decoded to, on either edge,
  /// at [devicePixelRatio]: its size on screen, rounded up to the next
  /// [decodeStep] so the picture is never decoded smaller than it is shown.
  static int decodeExtentFor(double extent, double devicePixelRatio) {
    final steps = (extent * devicePixelRatio / decodeStep).ceil();
    return math.max(1, steps) * decodeStep;
  }

  @override
  State<EventTimelinePhotoThumbnail> createState() =>
      _EventTimelinePhotoThumbnailState();
}

class _EventTimelinePhotoThumbnailState
    extends State<EventTimelinePhotoThumbnail> {
  /// The decode size of the picture last shown, null until there is one.
  /// `Image` reports no frame again for each new decode even while
  /// `gaplessPlayback` still paints the last one, so the fill is told apart
  /// from a reload by this, not by the frame.
  int? _shownDecodeExtent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final extent = widget.extent;
    final placeholder = SizedBox(
      width: extent,
      height: extent * EventTimelinePhotoThumbnail.placeholderAspect,
      child: ColoredBox(color: tokens.colors.background.level03),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radii.m),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: extent, maxHeight: extent),
        child: _picture(
          EventTimelinePhotoThumbnail.decodeExtentFor(
            extent,
            MediaQuery.devicePixelRatioOf(context),
          ),
          placeholder,
        ),
      ),
    );
  }

  /// The photo decoded to [decodeExtent]. Until a picture has been shown,
  /// [placeholder] stands in while it loads and when it fails. After that
  /// the shown picture stays through a decode at another size — and when
  /// that decode fails, by falling back to the size that last succeeded.
  Widget _picture(int decodeExtent, Widget placeholder) {
    return Image(
      // `fit` bounds both edges and keeps the picture's own shape.
      image: ResizeImage(
        widget.photo.image,
        width: decodeExtent,
        height: decodeExtent,
        policy: ResizeImagePolicy.fit,
      ),
      fit: BoxFit.contain,
      // A changed decode size keeps the shown picture until the new one
      // has a frame.
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, _) {
        if (frame != null) _shownDecodeExtent = decodeExtent;
        return _shownDecodeExtent == null ? placeholder : child;
      },
      errorBuilder: (context, error, stackTrace) {
        final shown = _shownDecodeExtent;
        return shown == null || shown == decodeExtent
            ? placeholder
            : _picture(shown, placeholder);
      },
    );
  }
}
