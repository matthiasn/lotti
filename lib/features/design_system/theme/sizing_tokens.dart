/// Sizing design tokens: controls, tap targets, icon dimensions, and strokes.
///
/// Hand-authored rather than generated, for the same reasons as
/// `motion_tokens.dart`: these values are brightness-invariant (identical in
/// light and dark, so nothing lerps), and sizing is not a Figma *variable* in
/// this repo's export — the generator reads exactly `color` / `typography` /
/// `spacing` / `borderRadius`, and fabricating variable entries in
/// `tokens.json` would misrepresent the export. A small named `const` set is
/// the honest representation and the single source of truth.
///
/// Before these existed, call sites borrowed `tokens.spacing.stepN` as glyph
/// and stroke dimensions — which type-checked, but meant an icon resized
/// whenever the *gap* scale was retuned. Pick by role, not by number.
library;

/// Visible control dimensions.
///
/// These describe the control itself, not the spacing around it. Keeping the
/// two separate lets a glyph grow into reclaimed inset without changing the
/// surrounding row geometry.
abstract final class ControlSizes {
  /// 24 — the compact checkbox box. This fills the component's existing
  /// 24-high row instead of spending four of those pixels on outer padding.
  static const double checkbox = 24;

  /// 40 — the filled tile behind a leading glyph on a list row, where the
  /// chip anchors the row's left edge and carries its own visual weight (the
  /// device roster's per-device tile).
  ///
  /// Sized as a container rather than borrowed from `spacing.step8`, which is
  /// the same 40 today but is a *gap* and retunes independently of it.
  static const double iconChip = 40;

  /// 28 — the compact chip riding inside a card row, where the full
  /// [iconChip] would out-weigh the title it leads.
  static const double iconChipCompact = 28;

  /// 40 — the person avatar riding a composer header or a dense row, where
  /// the full [avatar] would out-weigh the line it leads.
  static const double avatarCompact = 40;

  /// 48 — the standard person avatar: an import row, the Photo card's face
  /// preview, anywhere a face stands beside a name at reading size. The
  /// companion's bust in the Day header is this size too, level with the
  /// header's icon buttons.
  static const double avatar = 48;

  /// 80 — the person page's hero avatar, the one overlapping the banner.
  ///
  /// These three are container dimensions for the same reason [iconChip] is:
  /// a face is a thing on the screen, not a gap between things, and the three
  /// sizes it comes in must not retune when the spacing scale does. They were
  /// `spacing.step8`, `step9` and `step11` — the same 40, 48 and 80 today.
  static const double avatarHero = 80;

  /// 168 — the height of the companion character beside the AI summary she
  /// reads aloud on a wide card, head to toe: tall enough to stand level with
  /// a three-line summary and its links, with her face and hands reading as
  /// gestures at full length. Her width follows from the framing she is
  /// shown in.
  ///
  /// Bounded above by the card's gutter: the side room of her framing hangs
  /// into the card padding, and at 168 that room (15.6) still fits inside
  /// it (16).
  ///
  /// A narrow card shows her bust in its header at [avatar] instead.
  ///
  /// A container dimension like [avatarHero]: she is a figure on the
  /// screen, and must not resize when the spacing scale is retuned.
  static const double companionCard = 168;

  /// 960 — the most width the companion's stage dialog takes on a wide
  /// window: her full figure in one half, the summary she speaks in the
  /// other at a comfortable measure. A smaller window shrinks it.
  static const double companionStageDialogWidth = 960;

  /// 720 — the most height the companion's stage dialog takes: tall enough
  /// that her mouth shapes read clearly, short of filling a laptop screen.
  static const double companionStageDialogHeight = 720;

  /// 64 — the square thumbnail standing in for a media entry that has been
  /// collapsed (the collapsed image card's preview).
  ///
  /// Larger than [iconChip] because this carries a real photograph rather than
  /// a glyph, and a 40-square reduces a screenshot to an unreadable smear.
  /// Bounded well below a card's full width because a run of collapsed images
  /// must still read as a list rather than a gallery — the point of collapsing
  /// is that the entry stops competing for the column.
  ///
  /// A container dimension, deliberately not borrowed from the spacing scale:
  /// it is the picture's size, and must not resize when gaps are retuned.
  static const double mediaThumbnail = 64;

  /// 200 — the longest edge of a photo on a timeline row with room to spare
  /// (an event's timeline on a desktop column, the photo's analysis sheet):
  /// the whole picture fitted into a square this size, so a landscape photo
  /// is this wide and a portrait one this tall.
  ///
  /// Far above [mediaThumbnail] because here the photo is the row's content
  /// rather than a stand-in for a collapsed entry, and bounded so the words
  /// beside it keep most of the column.
  static const double timelinePhoto = 200;

  /// 112 — the same photo on a narrow row, where [timelinePhoto] would leave
  /// the caption beside it a column too thin to read. Still large enough to
  /// tell what the picture shows.
  static const double timelinePhotoCompact = 112;

  /// 0.4 — the share of a timeline row's width its photo's longest edge
  /// takes between [timelinePhotoCompact] and [timelinePhoto]. A fraction
  /// rather than a dimension: under a half, so the caption beside the photo
  /// always has the wider part of the row.
  static const double timelinePhotoShare = 0.4;
}

/// Pointer interaction targets.
abstract final class TapTargets {
  /// 48 — the recommended mobile touch target.
  ///
  /// Components opt into this only where the containing layout already owns a
  /// 48-high slot; the target must not silently inflate compact list rhythm.
  ///
  /// `DesignSystemIconAction` is the exception, and takes the floor
  /// unconditionally: a glyph-only control has no label to borrow hit area
  /// from, so a compact target is its *only* target. It therefore occupies
  /// 48×48 and grows the row it sits in — which is why it belongs in card
  /// headers and panel corners rather than dense rows.
  static const double minimum = 48;

  /// 44 — the platform guidance for touch, and the floor for a dense row of
  /// glyph-only controls that cannot afford [minimum].
  ///
  /// The one taker is `DesignSystemContactRow`: four targets sharing the
  /// narrowest column the app has (a 184 px rail) do not fit at 48 and do at
  /// 44. Anything with room for the recommended target takes [minimum].
  static const double compact = 44;
}

/// Where the system text scale stops being "a little bigger" and a layout
/// re-flows: an avatar steps aside for its title, an action bar stacks, a
/// one-line meta row may take two. One number, so the composer, the modal
/// bar and the selection rows change shape on the same setting.
abstract final class TextScales {
  /// 1.3 — above it, a component is on its large-text layout.
  static const double large = 1.3;
}

/// Icon dimensions, smallest to largest.
///
/// Pick by role: [xs]/[s] ride inside caption and meta rows, [m] is the
/// control-glyph tier (corner icon buttons), [l] leads callouts and banners
/// (the Material default optical size), and the hero tiers above it belong to
/// empty states and illustrative motifs.
abstract final class IconSizes {
  /// 12 — inline caption glyphs riding a text line.
  static const double xs = 12;

  /// 16 — list and meta-row glyphs.
  static const double s = 16;

  /// 18 — control glyphs: corner icon buttons, dense actions.
  static const double m = 18;

  /// 24 — leading glyphs on callouts, banners and headers.
  static const double l = 24;

  /// 32 — empty-state support glyphs.
  static const double xl = 32;

  /// 40 — illustrative motif glyphs (the smaller device of a pair).
  static const double xxl = 40;

  /// 48 — hero glyphs: the larger motif device, empty-state leads.
  static const double xxxl = 48;
}

/// Border stroke widths.
abstract final class BorderWidths {
  /// 1 — the default hairline: card outlines, callout frames, field shells.
  static const double hairline = 1;

  /// 2 — emphasized strokes: attention frames, active gate edges, painter
  /// linework.
  static const double emphasis = 2;
}

/// Plot heights for charts — the drawing area, not the card around it.
abstract final class ChartSizes {
  /// 140 — a chart riding inside a chat reply, low enough to keep the reply
  /// a reply.
  static const double inline = 140;

  /// 260 — a chart card's plot on a page or in a modal: the Insights and AI
  /// consumption cards.
  static const double card = 260;
}
