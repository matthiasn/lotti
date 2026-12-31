import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/ui/agent_chat_button.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/relationships/model/person_name.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/person_header.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/app_bar/glass_action_button.dart';
import 'package:lotti/widgets/app_bar/glass_back_button.dart';
import 'package:lotti/widgets/layout/report_height.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';

/// How tall a person's cover is right now, and how far it can fold.
@immutable
class PersonCoverExtent {
  const new({
    required this.height,
    required this.rest,
    required this.folded,
    required this.topPadding,
    required this.identityHeight,
    required this.onIdentityHeight,
    this.framed = false,
  });

  /// The cover's height in this frame, between [folded] and [rest].
  final double height;

  /// Its height while the page is at its top.
  final double rest;

  /// Its height as a bar: the status inset and the toolbar.
  final double folded;

  /// The status inset inside the cover. Zero while it is [framed].
  final double topPadding;

  /// The height the name block was last laid out at.
  final double identityHeight;

  /// Told the name block's height, after the frame that laid it out.
  final ValueChanged<double> onIdentityHeight;

  /// Whether the cover is a rounded picture across a wide page rather than
  /// the top of a phone's screen.
  final bool framed;

  /// 1 at rest, 0 folded.
  double get open =>
      rest <= folded ? 0 : ((height - folded) / (rest - folded)).clamp(0, 1);
}

/// Draws the cover at the extent the page asks for.
typedef PersonCoverBuilder = Widget Function(PersonCoverExtent extent);

/// A person's cover: their picture — or, without one, a field in their own
/// colour — with the way back, the agent and the menu at its top, and who
/// this is at its foot.
///
/// The picture is the user's own and can be anything: snow, a crowd, a page
/// of print. So nothing here trusts it. Behind the name block it is blurred,
/// which takes the detail out from between the letters, and shaded with black
/// at [shadeAlpha], which keeps white text readable on a white picture. The
/// shade is as tall as the block itself, however many lines the name takes
/// and however large the text is set; above it the picture is untouched.
class PersonCover extends StatelessWidget {
  const new({
    required this.relationship,
    required this.lastContactAt,
    required this.extent,
    required this.onBack,
    required this.onTalkToAgent,
    required this.onDelete,
    required this.hasAgent,
    this.onAvatarTap,
    super.key,
  });

  final RelationshipEntry relationship;
  final DateTime? lastContactAt;
  final PersonCoverExtent extent;
  final VoidCallback onBack;
  final VoidCallback onTalkToAgent;
  final Future<void> Function() onDelete;

  /// Whether this person has an agent to talk to.
  ///
  /// Not the same question as whether reminders are on. Unmarking someone,
  /// or making them dormant, stops the cadence but deliberately keeps the
  /// agent and its conversation — so gating this entry on enrolment would
  /// take away the only ordinary way back into a chat that still exists
  /// and still works at `/people/<id>/chat`. The page resolves it, because
  /// the page is what watches the agent.
  final bool hasAgent;

  /// Tapping the avatar — the door to the person's photo. Only while the
  /// cover is open: once it has folded, the avatar has faded.
  final VoidCallback? onAvatarTap;

  /// The black behind the name block. On a white picture it leaves white
  /// text at 8:1.
  static const double shadeAlpha = SurfaceAlphas.linework;

  /// The most of the window's height a cover opens to, as an event's does,
  /// so what follows it starts on the first screen.
  static const double _windowShare = 0.46;

  static const double _blurSigma = 12;

  /// The cover's height with room to spare: a picture gets the height to be
  /// one, a field in the person's colour only what the name needs.
  static double baseHeight(
    DsTokens tokens, {
    required bool hasPicture,
    bool framed = false,
  }) {
    final spacing = tokens.spacing;
    if (!hasPicture) return spacing.step13 + spacing.step11;
    return spacing.step13 * 2 + (framed ? spacing.step10 : spacing.step5);
  }

  /// The height at rest: [baseHeight], less in a low window, and always
  /// enough for the toolbar and the whole name block.
  static double restHeight(
    BuildContext context, {
    required bool hasPicture,
    required double identityHeight,
    double topPadding = 0,
    bool framed = false,
  }) =>
      topPadding +
      math.max(
        kToolbarHeight + identityHeight,
        math.min(
          baseHeight(
            context.designTokens,
            hasPicture: hasPicture,
            framed: framed,
          ),
          MediaQuery.sizeOf(context).height * _windowShare,
        ),
      );

  /// How large the picture is decoded for a cover [width] wide: half as much
  /// again as the cover's longer side, both ways. The picture fills the cover
  /// and is cropped, so one bounded to the cover's own box — a landscape
  /// photo on a phone — would be stretched to reach its height.
  static Size decodeBounds(
    DsTokens tokens, {
    required double width,
    bool framed = false,
  }) => Size.square(
    math.max(width, baseHeight(tokens, hasPicture: true, framed: framed)) * 1.5,
  );

  /// The darker end of the field behind a person without a picture.
  static Color fieldShade(Color hue) =>
      Color.lerp(hue, PhotoScrim.color, SurfaceAlphas.muted)!;

  @override
  Widget build(BuildContext context) {
    final bannerId = relationship.data.bannerImageId;
    if (bannerId == null) return _build(context, null);
    // The picture's file may not be on disk yet; the resolver rebuilds the
    // cover when it lands. Until there is something to show, the field is.
    return JournalImageResolver(
      imageId: bannerId,
      builder: (context, resolved) => _build(
        context,
        resolved == null || resolved.hasNothingToShow ? null : resolved,
      ),
    );
  }

  Widget _build(BuildContext context, ResolvedJournalImage? picture) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    // The name block is gone by the fold's halfway point: fading with the
    // whole fold, it was still half visible when it slid under the toolbar.
    final identityOpacity = ((extent.open - 0.5) * 2).clamp(0.0, 1.0);
    final folded = extent.height - extent.folded <= spacing.step2;

    final stack = Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: picture == null
              ? _ColourField(relationship: relationship)
              : _ShadedPicture(
                  picture: picture,
                  cropX: relationship.data.bannerCropX,
                  extent: extent,
                ),
        ),
        const _TapShield(),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            ignoring: identityOpacity == 0,
            child: Opacity(
              key: const ValueKey('person-hero-identity'),
              opacity: identityOpacity,
              child: ReportHeight(
                onChanged: extent.onIdentityHeight,
                child: _Identity(
                  relationship: relationship,
                  lastContactAt: lastContactAt,
                  framed: extent.framed,
                  onAvatarTap: onAvatarTap,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: extent.topPadding,
          left: spacing.step3,
          right: spacing.step3,
          height: kToolbarHeight,
          // As an app bar caps it: the bar's height does not grow.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: TextScales.large,
            child: LayoutBuilder(
              builder: (context, constraints) => _toolbar(
                context,
                folded: folded,
                width: constraints.maxWidth,
              ),
            ),
          ),
        ),
      ],
    );
    return extent.framed
        ? ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radii.l),
            child: stack,
          )
        // The blur reaches past the picture's own edge.
        : ClipRect(child: stack);
  }

  Widget _toolbar(
    BuildContext context, {
    required bool folded,
    required double width,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final gap = SizedBox(width: tokens.spacing.step3);
    // On the desktop split the list pane can fold away; the cover then
    // carries the control that brings it back, beside the back button, so
    // the page never overlays a second bar on its own chrome.
    final split = ListDetailFocusTraversal.maybeOf(context);
    final listHidden = split != null && !split.listPaneVisible;
    // What the discs and the gaps leave the agent's button, so a long label
    // ends in an ellipsis instead of pushing the menu off the screen.
    final discs = listHidden ? 3 : 2;
    final agentWidth = math
        .max(
          0,
          width -
              discs * GlassActionButton.defaultSize -
              2 * tokens.spacing.step3 -
              (discs - 1) * tokens.spacing.step2,
        )
        .toDouble();
    return Row(
      children: [
        GlassBackButton(
          onPressed: onBack,
          backgroundColor: PhotoNeutralGlass.fill,
          containerSize: GlassActionButton.defaultSize,
        ),
        if (listHidden) ...[
          SizedBox(width: tokens.spacing.step2),
          GlassActionButton(
            key: const ValueKey('people-show-list-pane'),
            tooltip: messages.listPaneShowTooltip,
            semanticLabel: messages.listPaneShowTooltip,
            fill: PhotoNeutralGlass.fill,
            onTap: split.showListPane,
            child: const Icon(
              LottiIcons.sidebar,
              size: IconSizes.l,
              color: PhotoNeutralGlass.glyph,
            ),
          ),
        ],
        gap,
        Expanded(
          // Swapped rather than faded with the fold: while the cover is open
          // the bar holds nothing at all, so the name exists exactly once on
          // the page at any time.
          child: AnimatedSwitcher(
            // With reduced motion the name simply appears.
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : MotionDurations.short3,
            // An unkeyed fade, so the switcher numbers each entry: the
            // default one is keyed by its child's key, and a name folded in
            // and out faster than the fade left two outgoing titles under
            // one key.
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: folded
                ? IgnorePointer(
                    key: const ValueKey('person-hero-title'),
                    child: Text(
                      // The name the page addresses them by: the full one
                      // ended under an ellipsis here.
                      relationship.shortName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.subtitle.subtitle1
                          .copyWith(
                            color: PhotoNeutralGlass.glyph,
                          ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        gap,
        // Only where there is an agent: a door above "No agent for this
        // person" offered a conversation with something that does not exist.
        if (hasAgent) ...[
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: agentWidth),
            child: AgentChatButton(
              key: const ValueKey('person-talk-to-agent'),
              onPressed: onTalkToAgent,
              fill: PhotoNeutralGlass.fill,
              foreground: PhotoNeutralGlass.glyph,
            ),
          ),
          SizedBox(width: tokens.spacing.step2),
        ],
        PersonMenuButton(
          relationship: relationship,
          onDelete: onDelete,
          hasAgent: hasAgent,
          glyphColor: PhotoNeutralGlass.glyph,
          fill: PhotoNeutralGlass.fill,
        ),
      ],
    );
  }
}

/// Keeps a tap on the picture from landing on the row that has scrolled
/// behind it, and lets everything else through: a drag or a turn of the
/// wheel on the cover still scrolls the page under it.
class _TapShield extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => MouseRegion(
    hitTestBehavior: HitTestBehavior.translucent,
    cursor: SystemMouseCursors.basic,
    child: GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () {},
      onLongPress: () {},
    ),
  );
}

/// The picture, sharp above the name block and blurred and shaded behind it.
class _ShadedPicture extends StatelessWidget {
  const new({
    required this.picture,
    required this.cropX,
    required this.extent,
  });

  final ResolvedJournalImage picture;
  final double cropX;
  final PersonCoverExtent extent;

  @override
  Widget build(BuildContext context) {
    // Where the shade comes in: this far above the name block it is nothing.
    final fade = context.designTokens.spacing.step10;
    final shade = extent.identityHeight + fade;
    // Bounded by the cover at its full height, so a scroll never re-keys it.
    final image = LayoutBuilder(
      builder: (context, constraints) => ThumbHashBackedImage(
        key: ValueKey(picture.path),
        thumbHash: picture.thumbHash,
        image: picture.fileExists
            ? boundedFileImage(
                picture.path,
                bounds: PersonCover.decodeBounds(
                  context.designTokens,
                  width: constraints.maxWidth,
                  framed: extent.framed,
                ),
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              )
            : null,
        alignment: Alignment(cropX * 2 - 1, 0),
      ),
    );
    const clear = Colors.transparent;
    return Stack(
      fit: StackFit.expand,
      children: [
        KeyedSubtree(key: const ValueKey('person-hero-banner'), child: image),
        ShaderMask(
          key: const ValueKey('person-hero-blur'),
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) =>
              const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [clear, PhotoScrim.color],
              ).createShader(
                Rect.fromLTWH(0, rect.height - shade, rect.width, fade),
              ),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: PersonCover._blurSigma,
              sigmaY: PersonCover._blurSigma,
              tileMode: TileMode.clamp,
            ),
            child: image,
          ),
        ),
        // Over the top, for the glass controls.
        Positioned(
          key: const ValueKey('person-hero-scrim'),
          top: 0,
          left: 0,
          right: 0,
          height: extent.folded,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  PhotoScrim.color.withValues(alpha: PhotoScrim.topAlpha),
                  clear,
                ],
              ),
            ),
          ),
        ),
        // Anchored to the foot and never shorter than the toolbar, so the
        // folded bar, whose title stands on the same picture, is all shade.
        Positioned(
          key: const ValueKey('person-hero-shade'),
          left: 0,
          right: 0,
          bottom: 0,
          height: math.max(shade, extent.folded + fade),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, fade / math.max(shade, extent.folded + fade)],
                colors: [
                  clear,
                  PhotoScrim.color.withValues(alpha: PersonCover.shadeAlpha),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The cover of a person without a picture: their own colour, the one their
/// avatar wears on every surface, with their initial standing large in it.
///
/// The light theme's ramp in both themes — it is the one made to carry
/// contrast against white, and white is what stands on it here.
class _ColourField extends StatelessWidget {
  const new({required this.relationship});

  final RelationshipEntry relationship;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final hue = personaAccentForId(relationship.id, Brightness.light);
    return DecoratedBox(
      key: const ValueKey('person-hero-field'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [hue, PersonCover.fieldShade(hue)],
        ),
      ),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.fitHeight,
          alignment: AlignmentDirectional.centerEnd,
          clipBehavior: Clip.hardEdge,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
            child: Text(
              personaInitial(relationship.data.title),
              textScaler: TextScaler.noScaling,
              style: tokens.typography.styles.display.display0.copyWith(
                color: PhotoNeutralGlass.glyph.withValues(
                  alpha: SurfaceAlphas.tint,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Who this is: the face, the group they are in — changeable where it is
/// read — the full wrapping name, and when the two last spoke.
class _Identity extends StatelessWidget {
  const new({
    required this.relationship,
    required this.lastContactAt,
    required this.framed,
    required this.onAvatarTap,
  });

  final RelationshipEntry relationship;
  final DateTime? lastContactAt;
  final bool framed;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final spacing = tokens.spacing;
    final data = relationship.data;
    const ink = PhotoNeutralGlass.glyph;
    // The timestamp inside the one-liner, kept as its own substring so its
    // figures can be set as every other date on the page.
    final spokeAt = lastContactAt == null
        ? null
        : relationshipTimestampLabelOf(context, lastContactAt!);
    final oneLiner = [
      if (data.nickname case final nickname? when nickname.isNotEmpty) nickname,
      if (spokeAt == null)
        messages.relationshipJustAdded
      else
        messages.relationshipLastSpoke(spokeAt),
    ].join(' · ');
    final side = framed ? spacing.step6 : spacing.step5;

    return Padding(
      padding: EdgeInsets.only(left: side, right: side, bottom: side),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // The initial inside the circle is decoration to a screen reader;
          // the label says what the tap opens.
          Semantics(
            button: onAvatarTap != null,
            label: messages.relationshipPhotoSheetTitle(data.title),
            excludeSemantics: true,
            child: GestureDetector(
              key: const ValueKey('person-hero-avatar-tap'),
              behavior: HitTestBehavior.opaque,
              onTap: onAvatarTap,
              child: PersonaAvatar(
                initial: personaInitial(data.title),
                // White, not the person's hue: it stands on their picture or
                // on a field of that very hue.
                accent: ink,
                size: framed ? ControlSizes.avatarHero : ControlSizes.avatar,
                imageId: data.avatarImageId,
                crop: data.avatarCrop,
              ),
            ),
          ),
          SizedBox(width: framed ? spacing.step5 : spacing.step4),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryCrumb(
                  entryId: relationship.meta.id,
                  categoryId: relationship.meta.categoryId,
                  ink: ink,
                ),
                IgnorePointer(
                  child: Text(
                    data.title,
                    style: framed
                        ? tokens.typography.styles.heading.heading1.copyWith(
                            color: ink,
                          )
                        : calmDisplayStyle(tokens, color: ink),
                  ),
                ),
                SizedBox(height: spacing.step1),
                IgnorePointer(
                  child: RelationshipLineWithDate(
                    key: const ValueKey('person-one-liner'),
                    text: oneLiner,
                    date: spokeAt,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
