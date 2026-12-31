import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/features/events/service/event_story_video.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_frame.dart';
import 'package:lotti/features/events/ui/widgets/event_share_instruction.dart';
import 'package:lotti/features/events/ui/widgets/event_share_options.dart';
import 'package:lotti/features/events/ui/widgets/event_share_preview.dart';
import 'package:lotti/features/events/ui/widgets/event_share_proposal.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/misc/wolt_modal_config.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/modal/wide_wolt_dialog_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

/// Lets the user pick what of an event is shared, and as what.
///
/// Nothing is written and nothing leaves the device before the button at its
/// foot is pressed.
Future<void> showEventShareSheet({
  required BuildContext context,
  required String eventId,
  required EventShareSource source,
}) async {
  final messages = context.messages;
  final outcome = await ModalUtils.showWoltModal<EventShareOutcome>(
    context: context,
    useRootNavigator: true,
    showDragHandle: false,
    modalTypeBuilder: (context) =>
        MediaQuery.sizeOf(context).width < WoltModalConfig.pageBreakpoint
        ? const WoltBottomSheetType(forceMaxHeight: true)
        : const _ShareDialogType(),
    pageListBuilder: (context) => [
      NonScrollingWoltModalSheetPage(
        backgroundColor: ModalUtils.getModalBackgroundColor(context),
        child: EventShareSheet(eventId: eventId, source: source),
      ),
    ],
  );
  if (outcome?.name case final name? when context.mounted) {
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: messages.eventShareSaved(name),
    );
  }
}

/// As high as the window allows, for the pages beside the list.
class _ShareDialogType extends WideWoltDialogType {
  const new() : super(widthFraction: 0.85);

  static const double _widest = 1280;

  @override
  BoxConstraints layoutModal(Size availableSize) {
    final base = super.layoutModal(availableSize);
    final width = math.min(base.maxWidth, _widest);
    final height = availableSize.height - WoltDialogType.minPadding;
    return BoxConstraints.tightFor(width: width, height: height);
  }
}

class EventShareSheet extends ConsumerStatefulWidget {
  const new({required this.eventId, required this.source, super.key});

  final String eventId;
  final EventShareSource source;

  @override
  ConsumerState<EventShareSheet> createState() => _EventShareSheetState();
}

class _EventShareSheetState extends ConsumerState<EventShareSheet> {
  final GlobalKey _button = GlobalKey();
  EventSharePreview? _preview;
  bool _isBusy = false;

  /// How much of the file is made.
  double _done = 0;
  bool _hasFailed = false;

  /// What the user says is to change.
  final TextEditingController _words = TextEditingController();

  NotifierProvider<EventShareChoiceController, EventShareChoice?> get _choice =>
      eventShareChoiceProvider(widget.eventId);
  NotifierProvider<EventShareDirector, EventShareDirection> get _direction =>
      eventShareDirectorProvider(widget.eventId);
  EventShareDirector get _director => ref.read(_direction.notifier);

  /// Lays out the pages as they are, or will be if the user agrees.
  void _show() {
    final choice = ref.read(_choice);
    if (choice == null) return;
    _preview!
        .show(ref.read(_direction).over(choice, widget.source))
        .onError(_failed);
  }

  /// Paper has a light map, and a story a dark one. Listened to, because tiles
  /// nobody listens to are thrown away.
  late final Map<EventShareFormat, ProviderSubscription<MapTiles>> _tiles;

  MapTiles _tilesFor(EventShareFormat format) => _tiles[format]!.read();

  @override
  void initState() {
    super.initState();
    _tiles = {
      for (final format in EventShareFormat.values)
        format: ref.listenManual(
          mapTilesProvider(switch (format) {
            EventShareFormat.pdf => Brightness.light,
            EventShareFormat.story => Brightness.dark,
          }),
          (_, _) {},
        ),
    };
    // The list is opened with it, which providers do not allow while a widget
    // is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(_choice.notifier).open(widget.source);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preview != null) return;
    final messages = context.messages;
    _preview = EventSharePreview(
      source: widget.source,
      labels: (
        credit: messages.eventShareCredit,
        pageOf: messages.eventSharePageOf,
      ),
      withPeople: messages.eventShareWith,
      tilesFor: _tilesFor,
      read: ref.read(eventPhotoReaderProvider),
    );
    ref
      ..listenManual(_choice, (_, _) => _show(), fireImmediately: true)
      ..listenManual(_direction, (before, now) {
        // Only what is proposed changes the pages.
        if (before?.rows != now.rows) _show();
      });
  }

  @override
  void dispose() {
    _preview?.dispose();
    _words.dispose();
    super.dispose();
  }

  Future<void> _frame(EventShareItem photo) async {
    final choice = ref.read(_choice)!;
    final (crop, detail) = (choice.crops[photo.id], choice.details[photo.id]);
    final framed = await EventPhotoFrame.show(
      context,
      EventPhotoFrame(
        path: photo.photoPath!,
        read: ref.read(eventPhotoReaderProvider),
        canSwitch: true,
        isCrop: crop != null && detail == null,
        crop: crop,
        detail: detail,
      ),
    );
    if (framed == null || !mounted) return;
    _director.change(
      (it) => framed.isCrop
          ? it.cropped(photo.id, framed.window)
          : it.zoomed(photo.id, framed.window),
    );
  }

  void _apply() {
    _director.apply(widget.source);
    _words.clear();
  }

  Future<ui.Image> _draw(EventSummaryPage page) =>
      _drawn(page, ref.read(eventPhotoReaderProvider));

  Future<ui.Image> _drawn(EventSummaryPage page, EventPhotoReader read) async {
    final tiles = _tilesFor(_preview!.format);
    return drawEventPage(
      page,
      paths: {
        for (final item in widget.source.items) item.id: ?item.photoPath,
      },
      tiles: tiles,
      outline: await ref.read(worldOutlineProvider.future),
      read: read,
    );
  }

  Future<void> _share() async {
    // An answer that is still to come is not to change what goes out.
    _director.dismiss();
    setState(() {
      _isBusy = true;
      _done = 0;
      _hasFailed = false;
    });
    final preview = _preview!;
    final inFlight = EventPhotosInFlight(ref.read(eventPhotoReaderProvider));
    try {
      // What was ticked last may still be on its way into the pages.
      await preview.settled;
      if (!mounted) return;
      final file = await ref.read(eventShareFileProvider)(
        preview.pages!,
        format: preview.format,
        title: widget.source.title,
        draw: (page) => _drawn(page, inFlight.read),
        onProgress: (done) {
          if (mounted) setState(() => _done = done);
        },
        isCancelled: () => !mounted,
      );
      // Closed in the meantime: it was not meant to go out after all.
      if (!mounted || file == null) return;
      final box = _button.currentContext?.findRenderObject() as RenderBox?;
      final outcome = await ref.read(eventShareHandoverProvider)(
        file,
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
      if (!mounted) return;
      if (outcome.isDone) return Navigator.of(context).pop(outcome);
      setState(() => _isBusy = false);
    } on Object catch (error, stackTrace) {
      _failed(error, stackTrace);
    } finally {
      inFlight.dispose();
    }
  }

  void _failed(Object? error, StackTrace stackTrace) {
    if (!mounted) return;
    ref
        .read(domainLoggerProvider)
        .error(
          LogDomain.persistence,
          error ?? 'no pages',
          stackTrace: stackTrace,
          subDomain: 'eventShare',
        );
    setState(() {
      _isBusy = false;
      _hasFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final choice = ref.watch(_choice);
    final direction = ref.watch(_direction);
    if (choice == null) return const SizedBox.expand();
    final preview = _preview!;
    final line = Divider(
      height: BorderWidths.hairline,
      thickness: BorderWidths.hairline,
      color: tokens.colors.decorative.level01,
    );
    return ListenableBuilder(
      listenable: preview,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wide;
          final isLow = constraints.maxHeight < _low;
          final pages = ColoredBox(
            color: tokens.colors.background.level02,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: EventSharePages(
                    preview: preview,
                    draw: _draw,
                    isWide: isWide,
                  ),
                ),
                _Status(preview, isProposed: direction.isOpen),
              ],
            ),
          );
          // On a low screen, or over a keyboard, it scrolls with the rest.
          final head = !isWide && isLow
              ? SizedBox(height: _previewHeight, child: pages)
              : null;
          // One thing at a time: what is proposed is decided on first.
          final list = direction.isOpen
              ? ListView(
                  children: [
                    ?head,
                    EventShareProposal(
                      eventId: widget.eventId,
                      source: widget.source,
                      choice: choice,
                      said: _words.text.trim(),
                    ),
                  ],
                )
              : _list(choice, head: head);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(choice),
              line,
              if (!isWide && !isLow)
                SizedBox(height: _previewHeight, child: pages),
              Expanded(
                key: const ValueKey('list'),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: _listWidth, child: list),
                          Expanded(child: pages),
                        ],
                      )
                    : list,
              ),
              line,
              _footer(direction, isWide: isWide),
            ],
          );
        },
      ),
    );
  }

  static const double _wide = 840;
  static const double _low = 600;
  static const double _listWidth = 400;
  static const double _previewHeight = 304;

  Widget _header(EventShareChoice choice) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step3,
        tokens.spacing.step3,
        tokens.spacing.step4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step3,
        children: [
          Row(
            children: [
              Expanded(
                child: ModalUtils.modalTitle(
                  context,
                  messages.eventShareTitle,
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(LottiIcons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          IgnorePointer(
            ignoring: _isBusy,
            child: DsSegmentedToggle<EventShareFormat>(
              touch: true,
              segments: [
                DsSegment(EventShareFormat.pdf, messages.eventSharePdf),
                DsSegment(EventShareFormat.story, messages.eventShareStory),
              ],
              selected: choice.format,
              onChanged: (format) => ref
                  .read(_choice.notifier)
                  .change((it) => it.copyWith(format: format)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(EventShareChoice choice, {Widget? head}) {
    final tokens = context.designTokens;
    final stops = choice.ordered(widget.source.stops);
    final numbers = eventStopNumbers(
      stops,
      _preview!.drawable(choice),
      canMap: _preview!.canMap,
    );
    final firstAfter = stops.indexWhere((stop) => stop.isAfterEvent);
    return IgnorePointer(
      ignoring: _isBusy,
      child: ExcludeFocus(
        excluding: _isBusy,
        child: ListView.builder(
          padding: EdgeInsets.only(bottom: tokens.spacing.step5),
          itemCount: stops.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?head,
                  EventShareInstruction(
                    eventId: widget.eventId,
                    source: widget.source,
                    words: _words,
                  ),
                  EventShareSwitches(
                    eventId: widget.eventId,
                    source: widget.source,
                    choice: choice,
                    canMap: _preview!.canMap,
                  ),
                ],
              );
            }
            final stop = stops[index - 1];
            return Padding(
              padding: EdgeInsets.only(top: tokens.spacing.step5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (index - 1 == firstAfter)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.step5,
                        vertical: tokens.spacing.step3,
                      ),
                      child: Text(
                        context.messages.eventShareAfterEvent,
                        style: tokens.typography.styles.subtitle.subtitle2
                            .copyWith(color: tokens.colors.text.mediumEmphasis),
                      ),
                    ),
                  EventShareStopSection(
                    eventId: widget.eventId,
                    stop: stop,
                    choice: choice,
                    number: numbers[stop.id],
                    onFrame: _frame,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _footer(EventShareDirection direction, {required bool isWide}) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final preview = _preview!;
    final share = DesignSystemButton(
      key: _button,
      label: isMobile ? messages.eventShareShare : messages.eventShareSave,
      size: DesignSystemButtonSize.large,
      fullWidth: !isWide,
      isLoading: _isBusy,
      onPressed: preview.pages == null || preview.isEmpty || _isBusy
          ? null
          : _share,
    );
    // Nothing is shared before what is proposed is decided on.
    final (left, right) = direction.isOpen
        ? (
            DesignSystemButton(
              label: messages.cancelButton,
              size: DesignSystemButtonSize.large,
              variant: DesignSystemButtonVariant.quiet,
              onPressed: _director.dismiss,
            ),
            DesignSystemButton(
              label: messages.projectProposalApply,
              size: DesignSystemButtonSize.large,
              fullWidth: !isWide,
              onPressed: direction.canApply ? _apply : null,
            ),
          )
        : (
            direction.earlier.isEmpty
                ? null
                : DesignSystemButton(
                    label: messages.designSystemUndoLabel,
                    size: DesignSystemButtonSize.large,
                    variant: DesignSystemButtonVariant.quiet,
                    onPressed: _isBusy ? null : _director.undo,
                  ),
            share,
          );
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.step5),
        child: Column(
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.stretch,
          spacing: tokens.spacing.step3,
          children: [
            if (_hasFailed)
              Semantics(
                liveRegion: true,
                child: Text(
                  messages.eventReportFailed,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.alert.error.defaultColor,
                  ),
                ),
              ),
            if (_isBusy)
              DesignSystemProgressBar(
                value: _done,
                semanticsLabel: messages.eventShareTitle,
              ),
            Row(
              mainAxisSize: isWide ? MainAxisSize.min : MainAxisSize.max,
              spacing: tokens.spacing.step3,
              children: [
                ?left,
                if (isWide) right else Expanded(child: right),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _minutes(Duration length) {
  final seconds = length.inSeconds;
  return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
}

/// How much it comes to.
class _Status extends StatelessWidget {
  const new(this.preview, {required this.isProposed});

  final EventSharePreview preview;

  /// Whether it is what would come of a proposal, and not yet of what is ticked.
  final bool isProposed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final pages = preview.pages?.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step3,
        tokens.spacing.step5,
        tokens.spacing.step3,
      ),
      child: Text(
        [
          if (isProposed) messages.eventSharePreview,
          if (pages != null)
            switch (preview.format) {
              EventShareFormat.pdf => messages.eventSharePages(pages),
              EventShareFormat.story => _minutes(storyLength(preview.pages!)),
            },
          if (preview.photoCount > 0)
            messages.eventsMetricPhotos(preview.photoCount),
        ].join(' · '),
        textAlign: TextAlign.center,
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
