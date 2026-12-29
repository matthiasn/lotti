part of 'event_detail_view.dart';

/// Holds the page's scroll controller, knows how tall the words over the cover
/// were laid out, for the bar above them, and carries a key for them, which moves the words between the cover's
/// two forms with a title half typed.
class _HeroLayout extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(BuildContext context, _HeroLayoutState layout) builder;

  @override
  State<_HeroLayout> createState() => _HeroLayoutState();
}

class _HeroLayoutState extends State<_HeroLayout> {
  final GlobalKey contentKey = GlobalKey();

  /// The page's own, which keeps the reader's place while the page changes
  /// above it.
  final scrollController = ViewportStableScrollController();

  /// Everything over the photo, its padding included.
  double contentHeight = 0;

  /// The part of it below the title.
  double belowTitleHeight = 0;

  void onContentHeight(double height) {
    if (mounted) setState(() => contentHeight = height);
  }

  void onBelowTitleHeight(double height) {
    if (mounted) setState(() => belowTitleHeight = height);
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
    controller: scrollController,
    child: widget.builder(context, this),
  );
}

/// The page's pinned bar — back, the menu and, once the cover's title has
/// scrolled away, the event's name.
///
/// On a wide pane it is a plain bar over the content column, and the cover is
/// a framed picture below it. On a narrow one it opens into the full-width
/// cover itself, with its two buttons on the photo until the cover folds.
class _HeroBar extends StatelessWidget {
  const new({
    required this.title,
    required this.framed,
    required this.gutter,
    required this.coverHeight,
    required this.layout,
    required this.cover,
    this.onBack,
    this.onDelete,
    this.onChangeCover,
    this.onShowInTunnel,
  });

  final String title;

  /// Whether the cover is the framed picture below this bar.
  final bool framed;

  /// The blank beside the content column.
  final double gutter;

  /// The least height the cover takes.
  final double coverHeight;
  final _HeroLayoutState layout;

  /// The cover this bar opens into, unless it is [framed].
  final Widget cover;
  final VoidCallback? onBack;
  final VoidCallback? onDelete;
  final VoidCallback? onChangeCover;
  final VoidCallback? onShowInTunnel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    // Larger text makes the cover taller instead of being cut off.
    final openHeight = math.max(
      coverHeight,
      layout.contentHeight + (framed ? 0 : kToolbarHeight),
    );
    final titleGoneAt =
        openHeight - (framed ? layout.belowTitleHeight : kToolbarHeight);
    // The button's glyph, not its wider target, stands on the column's edge.
    final edge = framed ? gutter - spacing.step4 : spacing.step2;

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final titleGone = constraints.scrollOffset >= titleGoneAt;
        final onPhoto = !framed && !titleGone;
        return SliverAppBar(
          pinned: true,
          automaticallyImplyLeading: false,
          centerTitle: false,
          titleSpacing: spacing.step2,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: dsPageSurface(context),
          shape: titleGone
              ? Border(
                  bottom: BorderSide(color: tokens.colors.decorative.level01),
                )
              : null,
          expandedHeight: framed ? null : openHeight,
          leadingWidth: edge + TapTargets.minimum + (framed ? 0 : edge),
          leading: Padding(
            padding: EdgeInsets.only(left: edge),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _HeroBarButton(
                icon: LottiIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPhoto: onPhoto,
                onPressed: onBack,
              ),
            ),
          ),
          title: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : MotionDurations.short3,
            // Unkeyed, so a title scrolled in and out within one fade does
            // not leave two outgoing ones under the same key.
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: titleGone
                ? Text(
                    title,
                    key: const ValueKey('event-bar-title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          actions: [
            if (onDelete != null ||
                onChangeCover != null ||
                onShowInTunnel != null)
              _HeroMenuButton(
                onPhoto: onPhoto,
                onDelete: onDelete,
                onChangeCover: onChangeCover,
                onShowInTunnel: onShowInTunnel,
              ),
            SizedBox(width: edge),
          ],
          flexibleSpace: framed ? null : FlexibleSpaceBar(background: cover),
        );
      },
    );
  }
}

/// The event's cover photo with [child] over its lower edge.
///
/// With [minHeight] it is a box of its own, at least that tall and taller where
/// the words need it. Without, it fills the bar it stands in.
class _HeroCover extends StatelessWidget {
  const new({
    required this.card,
    required this.onContentHeight,
    required this.child,
    this.minHeight,
  });

  final EventCardData card;
  final ValueChanged<double> onContentHeight;
  final Widget child;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final minHeight = this.minHeight;
    final side = minHeight == null ? spacing.step5 : spacing.step6;
    final content = _ReportHeight(
      onChanged: onContentHeight,
      child: Padding(
        padding: EdgeInsets.only(
          left: side,
          right: side,
          top: spacing.step3,
        ),
        child: child,
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: EventCoverImage(
            image: card.coverImage,
            fallbackColor: card.categoryColor,
            cropX: card.coverCropX,
            scrim: EventCoverScrim.hero,
          ),
        ),
        if (minHeight != null)
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Align(
              alignment: Alignment.bottomLeft,
              heightFactor: 1,
              child: content,
            ),
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: content,
          ),
      ],
    );
  }
}

/// Reports the height its child was laid out at, after the frame.
class _ReportHeight extends SingleChildRenderObjectWidget {
  const new({required this.onChanged, required super.child});

  final ValueChanged<double> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportHeight(onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderReportHeight renderObject,
  ) => renderObject.onChanged = onChanged;
}

class _RenderReportHeight extends RenderProxyBox {
  new(this.onChanged);

  ValueChanged<double> onChanged;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(height));
  }
}

class _HeroContent extends StatelessWidget {
  const new({
    required this.card,
    required this.titleStyle,
    required this.onBelowTitleHeight,
    this.whenLabel,
    this.recapOneLiner,
    this.onRenameTitle,
    this.onTapCategory,
    this.onTapStatus,
    this.onTapLanguage,
    this.onTapDateTime,
    this.onSetRating,
    this.onSetNovelty,
    this.onAddCover,
    super.key,
  });

  final EventCardData card;
  final TextStyle titleStyle;
  final ValueChanged<double> onBelowTitleHeight;
  final String? whenLabel;

  /// The event agent's one-line recap, shown under the title. Null (no
  /// agent, or no recap yet) leaves the hero as title and date alone.
  final String? recapOneLiner;
  final ValueChanged<String>? onRenameTitle;
  final VoidCallback? onTapCategory;
  final VoidCallback? onTapStatus;

  /// Opens the language picker: the language every AI-written word about the
  /// event is kept in. Null leaves a set language read-only and hides the
  /// placeholder while none is set.
  final VoidCallback? onTapLanguage;
  final VoidCallback? onTapDateTime;
  final ValueChanged<double>? onSetRating;
  final ValueChanged<EventNovelty?>? onSetNovelty;
  final VoidCallback? onAddCover;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final fade = Colors.white.withValues(alpha: 0.85);
    // The hero carries the single, authoritative date/time (the body no longer
    // repeats it).
    final dateText = whenLabel ?? card.dateLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The cover affordance shows only while there is no cover; once one
        // is set, changing it lives in the overflow menu.
        if (card.coverImage == null && onAddCover != null) ...[
          _CoverActionButton(
            icon: LottiIcons.addPhoto,
            label: context.messages.eventsAddCoverPhoto,
            onTap: onAddCover!,
          ),
        ],
        // One row for the event's state: category, status and — once the
        // event has happened — its rating. It wraps rather than overflowing
        // when a long category name meets five stars on a phone. Each pill
        // stands in a full-height target, which also spaces the rows.
        Wrap(
          spacing: tokens.spacing.step2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (card.categoryName != null)
              _HeroTarget(
                onTap: onTapCategory,
                builder: (context, highlighted) => EventOverlayPill(
                  dotColor: card.categoryColor,
                  label: card.categoryName!,
                  highlighted: highlighted,
                ),
              )
            else if (onTapCategory != null)
              // No category yet, but editable: a clearly-additive placeholder.
              _HeroTarget(
                onTap: onTapCategory,
                builder: (context, highlighted) => EventOverlayPill(
                  icon: LottiIcons.add,
                  label: context.messages.habitCategoryLabel,
                  highlighted: highlighted,
                ),
              ),
            // Status is always shown (and tappable) since it's the core
            // editable state of an event.
            _HeroTarget(
              onTap: onTapStatus,
              builder: (context, highlighted) => EventOverlayPill(
                // The pill is a translucent black chip over the cover
                // photo in either theme, so it takes the dark-surface shade.
                dotColor: card.status.colorForBrightness(Brightness.dark),
                label: eventStatusLabel(context, card.status),
                highlighted: highlighted,
              ),
            ),
            if (_languageName(context) case final language?)
              _HeroTarget(
                onTap: onTapLanguage,
                builder: (context, highlighted) => EventOverlayPill(
                  label: language,
                  highlighted: highlighted,
                ),
              )
            else if (onTapLanguage != null)
              _HeroTarget(
                onTap: onTapLanguage,
                builder: (context, highlighted) => EventOverlayPill(
                  icon: LottiIcons.add,
                  label: context.messages.eventsLanguageLabel,
                  highlighted: highlighted,
                ),
              ),
            if (card.canBeRated)
              // On the pills' own black: gold alone is lost on a bright photo.
              Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    height: tokens.spacing.step6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(
                          alpha: EventOverlayPill.fillAlpha,
                        ),
                        borderRadius: BorderRadius.circular(
                          tokens.radii.badgesPills,
                        ),
                      ),
                    ),
                  ),
                  EventStarRating(
                    rating: card.stars,
                    onRatingChanged: onSetRating,
                  ),
                ],
              ),
            // A tap takes the answer back, and the question returns below.
            if (card.novelty case final novelty?)
              _HeroTarget(
                onTap: onSetNovelty == null ? null : () => onSetNovelty!(null),
                builder: (context, highlighted) => EventOverlayPill(
                  label: eventNoveltyLabel(context, novelty),
                  highlighted: highlighted,
                ),
              ),
          ],
        ),
        _EditableTitle(
          title: card.title,
          style: titleStyle,
          onRename: onRenameTitle,
        ),
        _ReportHeight(
          onChanged: onBelowTitleHeight,
          child: Padding(
            // The date's own target brings the rest of the bottom blank in.
            padding: EdgeInsets.only(bottom: tokens.spacing.step2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // What happened, in the event agent's words — the recap's one-liner,
                // read before the when and the summary card below the hero.
                if (recapOneLiner?.trim() case final oneLiner?
                    when oneLiner.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kProseMeasureWidth,
                    ),
                    child: Text(
                      oneLiner,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: styles.body.bodyLarge.copyWith(color: fade),
                    ),
                  ),
                ],
                _HeroTarget(
                  onTap: onTapDateTime,
                  builder: (context, highlighted) => _HeroTextFrame(
                    visible: highlighted,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LottiIcons.calendar,
                          size: IconSizes.s,
                          color: fade,
                        ),
                        SizedBox(width: tokens.spacing.step2),
                        Flexible(
                          child: Text(
                            dateText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: styles.body.bodyMedium.copyWith(color: fade),
                          ),
                        ),
                        if (onTapDateTime != null) ...[
                          SizedBox(width: tokens.spacing.step2),
                          Icon(LottiIcons.edit, size: IconSizes.s, color: fade),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

extension on _HeroContent {
  /// The event's language named in the reader's locale, or the bare code for
  /// one this build does not know; null while none is set.
  String? _languageName(BuildContext context) {
    final code = card.languageCode?.trim();
    if (code == null || code.isEmpty) return null;
    return SupportedLanguage.fromCode(code)?.localizedName(context) ?? code;
  }
}

/// The hero's one cover affordance, the "Add cover photo" pill: a glyph and
/// a word on a dark pill over the tinted gradient, shown while the event has
/// no cover.
class _CoverActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: TapTargets.minimum),
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: IconSizes.s, color: Colors.white),
                SizedBox(width: tokens.spacing.step3),
                Text(
                  label,
                  style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One control over the cover: whatever [builder] draws, in a target of
/// [TapTargets.minimum] height that the keyboard and a screen reader reach.
/// With [onTap] null it keeps its place in the row and is no control.
class _HeroTarget extends StatelessWidget {
  const new({required this.builder, this.onTap});

  final Widget Function(BuildContext context, bool highlighted) builder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget slot(Widget child) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TapTargets.minimum),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        alignment: Alignment.centerLeft,
        child: child,
      ),
    );
    if (onTap == null) return slot(builder(context, false));
    return Semantics(
      container: true,
      button: true,
      child: DsQuietInk(
        onTap: onTap,
        builder: (context, highlighted) => slot(builder(context, highlighted)),
      ),
    );
  }
}

/// The edge that says words over the photo can be edited, while the pointer or
/// the keyboard is on them. It is drawn around the words, so they stay put.
class _HeroTextFrame extends StatelessWidget {
  const new({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (visible)
          Positioned(
            left: -tokens.spacing.step2,
            right: -tokens.spacing.step2,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: PhotoNeutralGlass.fill,
                borderRadius: BorderRadius.circular(tokens.radii.s),
                border: Border.all(color: Colors.white),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

/// Tap-to-rename title rendered over the hero. Read-only when [onRename] is
/// null; otherwise a tap swaps in a borderless field that commits on submit or
/// when focus leaves.
class _EditableTitle extends StatefulWidget {
  const new({
    required this.title,
    required this.style,
    this.onRename,
  });

  final String title;
  final TextStyle style;
  final ValueChanged<String>? onRename;

  @override
  State<_EditableTitle> createState() => _EditableTitleState();
}

class _EditableTitleState extends State<_EditableTitle> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.title,
  );
  final FocusNode _focusNode = FocusNode();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _EditableTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.title != widget.title) {
      _controller.text = widget.title;
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _editing) _commit();
  }

  void _startEditing() {
    _controller
      ..text = widget.title
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.title.length,
      );
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNode.requestFocus(),
    );
  }

  void _commit() {
    final text = _controller.text.trim();
    setState(() => _editing = false);
    if (text.isNotEmpty && text != widget.title) widget.onRename?.call(text);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    if (_editing) {
      return TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLines: 2,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _commit(),
        style: style,
        cursorColor: Colors.white,
        decoration: const InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      );
    }

    final title = Text(
      widget.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (widget.onRename == null) return title;
    return Semantics(
      hint: context.messages.eventsEditTitleLabel,
      child: _HeroTarget(
        onTap: _startEditing,
        builder: (context, highlighted) =>
            _HeroTextFrame(visible: highlighted, child: title),
      ),
    );
  }
}

/// A button of the page's bar: a white glyph on a dark disc while it stands on
/// the photo, a plain glyph once the bar has a surface of its own.
class _HeroBarButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPhoto,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool onPhoto;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: TapTargets.minimum,
      child: Material(
        color: onPhoto ? PhotoNeutralGlass.fill : Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: tooltip,
          icon: Icon(
            icon,
            color: onPhoto
                ? PhotoNeutralGlass.glyph
                : context.designTokens.colors.text.highEmphasis,
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// The page's overflow menu: the cover, the time tunnel, deleting the event.
class _HeroMenuButton extends StatelessWidget {
  const new({
    required this.onPhoto,
    this.onDelete,
    this.onChangeCover,
    this.onShowInTunnel,
  });

  final bool onPhoto;

  final VoidCallback? onDelete;
  final VoidCallback? onChangeCover;
  final VoidCallback? onShowInTunnel;

  @override
  Widget build(BuildContext context) {
    return AgentSurfaceMenuButton(
      items: [
        if (onChangeCover != null)
          DesignSystemContextMenuItem(
            icon: LottiIcons.image,
            label: context.messages.eventsChangeCover,
            onTap: onChangeCover,
          ),
        if (onShowInTunnel != null)
          DesignSystemContextMenuItem(
            icon: LottiIcons.route,
            label: context.messages.timeTunnelShowIn,
            onTap: onShowInTunnel,
          ),
        if (onDelete != null)
          DesignSystemContextMenuItem(
            icon: LottiIcons.delete,
            label: context.messages.eventsDeleteEvent,
            isDestructive: true,
            startsGroup: true,
            onTap: onDelete,
          ),
      ],
      triggerBuilder: (context, open) => _HeroBarButton(
        icon: LottiIcons.more,
        tooltip: MaterialLocalizations.of(context).showMenuTooltip,
        onPhoto: onPhoto,
        onPressed: open,
      ),
    );
  }
}

/// Quiet placeholder under the Timeline header while nothing is linked yet.
/// It names what the action bar along the bottom edge adds — photos, notes,
/// a voice memo — so a fresh event reads as an invitation rather than a blank
/// gap, without being a second add button competing with that bar.
class _EmptyTimelineHint extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cs = context.colorScheme;
    // Full width, like the summary card above it, rather than a pill hugging
    // its sentence.
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: dsCardSurface(context),
        borderRadius: BorderRadius.circular(tokens.radii.m),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.step4),
          child: Text(
            label,
            style: tokens.typography.styles.body.bodyMedium.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
