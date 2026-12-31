import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/service/event_share_painter.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_story_view.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

/// The pages as they will be shared: side by side, or on a wide window under
/// one another as far as they do not fit.
class EventSharePages extends ConsumerWidget {
  const new({
    required this.preview,
    required this.draw,
    this.isWide = false,
    super.key,
  });

  final EventSharePreview preview;

  /// Draws a page as large as it is shared.
  final Future<ui.Image> Function(EventSummaryPage page) draw;
  final bool isWide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final pages = preview.pages;
    if (pages == null) return const Center(child: DesignSystemSpinner());
    final outline = ref.watch(worldOutlineProvider).value;
    final gap = tokens.spacing.step5;

    CustomPainter painterOf(EventSummaryPage page) => EventSummaryPainter(
      page: page,
      photos: preview.photos,
      tiles: preview.tilesFor(preview.format),
      outline: outline,
    );

    Widget page(int index) => _PageButton(
      label: _pageLabel(context, preview.format, index, pages.length),
      isSlide: preview.format == EventShareFormat.story,
      onTap: () => _open(context, index, painterOf),
      page: CustomPaint(painter: painterOf(pages[index])),
      shape: pages[index].size.aspectRatio,
    );

    if (!isWide) {
      return Center(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          padding: EdgeInsets.all(gap),
          itemCount: pages.length,
          separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.step4),
          itemBuilder: (_, index) => page(index),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = switch (preview.format) {
          EventShareFormat.pdf => (constraints.maxWidth - 2 * gap).clamp(
            0.0,
            _widestPage,
          ),
          EventShareFormat.story => _slideWidth,
        };
        return ListView(
          padding: EdgeInsets.all(gap),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < pages.length; i++)
                  SizedBox(width: width, child: page(i)),
              ],
            ),
          ],
        );
      },
    );
  }

  static const double _widestPage = 520;
  static const double _slideWidth = 184;

  void _open(
    BuildContext context,
    int index,
    CustomPainter Function(EventSummaryPage page) painterOf,
  ) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => switch (preview.format) {
        EventShareFormat.pdf => EventSharePageView(
          pages: preview.pages!,
          first: index,
          draw: draw,
        ),
        EventShareFormat.story => EventStoryView(
          slides: preview.pages!,
          first: index,
          draw: draw,
          painterOf: painterOf,
        ),
      },
    ),
  );
}

String _pageLabel(
  BuildContext context,
  EventShareFormat format,
  int index,
  int pages,
) => switch (format) {
  EventShareFormat.pdf => context.messages.eventSharePageNumber(
    index + 1,
    pages,
  ),
  EventShareFormat.story => context.messages.eventShareSlideNumber(
    index + 1,
    pages,
  ),
};

class _PageButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isSlide,
    required this.onTap,
    required this.page,
    required this.shape,
  });

  final String label;
  final bool isSlide;
  final VoidCallback onTap;
  final Widget page;
  final double shape;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return AspectRatio(
      aspectRatio: shape,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              isSlide ? tokens.radii.s : tokens.radii.xs,
            ),
            side: BorderSide(color: tokens.colors.decorative.level01),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              page,
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pages one at a time over the whole screen, as they will be in the file:
/// to look at closely before it is made.
class EventSharePageView extends StatefulWidget {
  const new({
    required this.pages,
    required this.first,
    required this.draw,
    super.key,
  });

  final List<EventSummaryPage> pages;
  final int first;
  final Future<ui.Image> Function(EventSummaryPage page) draw;

  @override
  State<EventSharePageView> createState() => _EventSharePageViewState();
}

class _EventSharePageViewState extends State<EventSharePageView> {
  late final _controller = PageController(initialPage: widget.first);
  late int _index = widget.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int by) => _controller.animateToPage(
    _index + by,
    duration: MotionDurations.medium2,
    curve: MotionCurves.standard,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final pages = widget.pages;
    return Scaffold(
      backgroundColor: PhotoScrim.color,
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            pageController: _controller,
            itemCount: pages.length,
            onPageChanged: (index) => setState(() => _index = index),
            backgroundDecoration: const BoxDecoration(color: PhotoScrim.color),
            builder: (context, index) =>
                PhotoViewGalleryPageOptions.customChild(
                  childSize: pages[index].size,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 3,
                  child: Semantics(
                    image: true,
                    label: messages.eventSharePageNumber(
                      index + 1,
                      pages.length,
                    ),
                    child: _DrawnPage(page: pages[index], draw: widget.draw),
                  ),
                ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step3),
              child: Row(
                spacing: tokens.spacing.step2,
                children: [
                  if (pages.length > 1) ...[
                    ImageViewerIconButton(
                      tooltip: messages.imageViewerPreviousTooltip,
                      icon: LottiIcons.chevronLeft,
                      onPressed: _index == 0 ? null : () => _go(-1),
                    ),
                    ImageViewerIconButton(
                      tooltip: messages.imageViewerNextTooltip,
                      icon: LottiIcons.chevronRight,
                      onPressed: _index == pages.length - 1
                          ? null
                          : () => _go(1),
                    ),
                  ],
                  const Spacer(),
                  ImageViewerIconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    icon: LottiIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawnPage extends StatefulWidget {
  const new({required this.page, required this.draw});

  final EventSummaryPage page;
  final Future<ui.Image> Function(EventSummaryPage page) draw;

  @override
  State<_DrawnPage> createState() => _DrawnPageState();
}

class _DrawnPageState extends State<_DrawnPage> {
  ui.Image? _image;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _draw();
  }

  Future<void> _draw() async {
    try {
      final image = await widget.draw(widget.page);
      if (!mounted) return image.dispose();
      setState(() => _image = image);
    } on Object {
      if (mounted) setState(() => _hasFailed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_image case final image?) {
      return RawImage(image: image);
    }
    return ColoredBox(
      color: widget.page.ground,
      child: Center(
        child: _hasFailed
            ? const Icon(LottiIcons.imageBroken)
            : const DesignSystemSpinner(),
      ),
    );
  }
}
