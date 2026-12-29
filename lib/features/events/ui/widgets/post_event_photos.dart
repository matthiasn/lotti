import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/post_event_days.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of the device from around the days of [post], for the user to
/// choose from. [town] is where the post is from, if it says so.
class PostEventPhotos extends ConsumerStatefulWidget {
  const new({required this.post, required this.town, super.key});

  final SocialPostEntry post;
  final String? town;

  @override
  ConsumerState<PostEventPhotos> createState() => _PostEventPhotosState();
}

class _PostEventPhotosState extends ConsumerState<PostEventPhotos> {
  late final AppLifecycleListener _lifecycle;

  DateTime get _at => widget.post.meta.dateFrom.toLocal();

  @override
  void initState() {
    super.initState();
    // Back from the system's settings there can be more to see.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final then = ref.read(photosAroundPostProvider(_at)).value;
        if (then?.access != PhotoAccess.all) _readAgain();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _readAgain() => ref.invalidate(photosAroundPostProvider(_at));

  Future<void> _askForMore(PhotoAccess access) async {
    await ref.read(photoLibraryProvider)?.askForMore(access);
    if (mounted) _readAgain();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final styles = tokens.typography.styles;
    final caption = styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final draft = ref.watch(postEventControllerProvider(widget.post.meta.id));
    final controller = ref.read(
      postEventControllerProvider(widget.post.meta.id).notifier,
    );
    final read = ref.watch(photosAroundPostProvider(_at));
    final then = read.value;

    Widget body;
    if (then == null) {
      body = _StripRoom(
        child: read.hasError
            ? Text(messages.eventsFromPostNoPhotos, style: caption)
            : const DesignSystemSpinner(),
      );
    } else if (then.access == PhotoAccess.none) {
      body = _AccessLine(
        text: messages.eventsFromPostNoAccess,
        action: messages.eventsFromPostAllow,
        onAsk: () => _askForMore(PhotoAccess.none),
      );
    } else {
      final choices = photoDaysAround(_at, [
        for (final photo in then.photos) photo.at,
      ]);
      final chosen = choices.containsKey(draft.days)
          ? draft.days!
          : choices.keys.first;
      final days = choices[chosen]!;
      final place = widget.post.geolocation;
      final town = widget.town;
      final near = draft.onlyHere && place != null && town != null
          ? ref.watch(
              photosNearPostProvider((at: _at, place: place, days: days)),
            )
          : null;
      final ofDays = [
        for (final photo in then.photos)
          if (days.holds(photo.at)) photo,
      ];
      final shown = near == null
          ? ofDays
          : [
              for (final photo in ofDays)
                if (near.value?.contains(photo.id) ?? false) photo,
            ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              spacing: tokens.spacing.step3,
              children: [
                for (final MapEntry(:key, value: range) in choices.entries)
                  _choice(
                    label: switch (key) {
                      PhotoDays.busy => _rangeLabel(context, range),
                      PhotoDays.day => messages.eventsFromPostThatDay,
                      PhotoDays.threeDays => messages.eventsFromPostThreeDays,
                      PhotoDays.week => messages.eventsFromPostWeek,
                    },
                    count: then.photos
                        .where((photo) => range.holds(photo.at))
                        .length,
                    selected: key == chosen,
                    onPressed: () =>
                        controller.change(draft.copyWith(days: key)),
                  ),
                if (town != null && place != null)
                  _choice(
                    label: messages.eventsFromPostOnly(town),
                    selected: draft.onlyHere,
                    onPressed: () => controller.change(
                      draft.copyWith(onlyHere: !draft.onlyHere),
                    ),
                  ),
              ],
            ),
          ),
          if (near != null && near.isLoading && !near.hasValue)
            const _StripRoom(child: DesignSystemSpinner())
          else if (shown.isEmpty)
            _StripRoom(
              child: Text(messages.eventsFromPostNoPhotos, style: caption),
            )
          else
            PostEventPhotoStrip(
              key: ValueKey((days, draft.onlyHere)),
              photos: shown,
              chosen: draft.photos.keys.toSet(),
              startAt: _at,
              onToggle: controller.toggle,
            ),
          if (then.access == PhotoAccess.some)
            _AccessLine(
              text: messages.eventsFromPostSomeAccess,
              action: messages.eventsFromPostChooseMore,
              onAsk: () => _askForMore(PhotoAccess.some),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: tokens.spacing.step3,
          children: [
            Expanded(
              child: Text(
                messages.eventsFromPostPhotos,
                style: styles.subtitle.subtitle2.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
            if (draft.photos.isNotEmpty)
              Text(
                messages.eventsFromPostChosen(draft.photos.length),
                style: caption,
              ),
          ],
        ),
        body,
      ],
    );
  }

  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback onPressed,
    int? count,
  }) => DesignSystemChip(
    label: label,
    semanticsLabel: count == null ? label : '$label, $count',
    trailing: count == null
        ? null
        : ExcludeSemantics(
            child: Text(
              '$count',
              style: context.designTokens.typography.styles.others.caption
                  .copyWith(
                    color: context.designTokens.colors.text.mediumEmphasis,
                  ),
            ),
          ),
    outlined: true,
    selected: selected,
    size: isDesktop
        ? DesignSystemChipSize.compactPill
        : DesignSystemChipSize.pillTouch,
    onPressed: onPressed,
  );

  /// "17–22 Sep", or "30 Aug – 2 Sep".
  static String _rangeLabel(BuildContext context, DayRange range) {
    final format = DateFormat(
      'd MMM',
      Localizations.localeOf(context).toString(),
    );
    final DayRange(:from, :to) = range;
    if (from == to) return format.format(from);
    return from.month == to.month
        ? '${from.day}–${format.format(to)}'
        : '${format.format(from)} – ${format.format(to)}';
  }
}

/// As high as the strip, so nothing below moves when the photos are there.
class _StripRoom extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: context.designTokens.spacing.step12,
    ),
    child: Center(child: child),
  );
}

/// Says what the system lets Lotti see, and leads to where that is changed.
class _AccessLine extends StatelessWidget {
  const new({required this.text, required this.action, required this.onAsk});

  final String text;
  final String action;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Wrap(
      spacing: tokens.spacing.step3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          text,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
        DesignSystemButton(
          label: action,
          variant: DesignSystemButtonVariant.tertiary,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: onAsk,
        ),
      ],
    );
  }
}

/// [photos] in a row, under the day of the one that is furthest left. It starts at
/// the day of [startAt]; a tap chooses a photo, and another one leaves it out.
class PostEventPhotoStrip extends StatefulWidget {
  const new({
    required this.photos,
    required this.chosen,
    required this.startAt,
    required this.onToggle,
    super.key,
  });

  /// The oldest first.
  final List<LibraryPhoto> photos;
  final Set<String> chosen;
  final DateTime startAt;
  final ValueChanged<LibraryPhoto> onToggle;

  @override
  State<PostEventPhotoStrip> createState() => _PostEventPhotoStripState();
}

class _PostEventPhotoStripState extends State<PostEventPhotoStrip> {
  ScrollController? _scroll;
  late double _extent;

  /// The first photo that is in full view.
  final ValueNotifier<int> _first = ValueNotifier(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final spacing = context.designTokens.spacing;
    _extent = spacing.step12 + spacing.step2;
    if (_scroll != null) return;
    final day = widget.startAt.dayAtMidnight;
    final start = widget.photos.indexWhere((it) => !it.at.isBefore(day));
    _first.value = start < 0 ? widget.photos.length - 1 : start;
    _scroll = ScrollController(initialScrollOffset: _first.value * _extent)
      ..addListener(_follow);
  }

  void _follow() => _first.value = (_scroll!.offset / _extent).round().clamp(
    0,
    widget.photos.length - 1,
  );

  @override
  void dispose() {
    _scroll?.dispose();
    _first.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step2,
      children: [
        ValueListenableBuilder(
          valueListenable: _first,
          builder: (context, first, _) => Text(
            DateFormat('EEE, d MMM', locale).format(
              widget.photos[first.clamp(0, widget.photos.length - 1)].at,
            ),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
        SizedBox(
          height: tokens.spacing.step12,
          child: ScrollConfiguration(
            // A mouse can pull it as a finger does.
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
            child: ListView.builder(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemExtent: _extent,
              itemCount: widget.photos.length,
              itemBuilder: (context, index) {
                final photo = widget.photos[index];
                return Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: tokens.spacing.step2,
                  ),
                  child: _Tile(
                    key: ValueKey(photo.id),
                    photo: photo,
                    isChosen: widget.chosen.contains(photo.id),
                    onTap: () => widget.onToggle(photo),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.photo,
    required this.isChosen,
    required this.onTap,
    super.key,
  });

  final LibraryPhoto photo;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final locale = Localizations.localeOf(context).toString();
    return Semantics(
      container: true,
      label:
          '${context.messages.eventsTimelinePhoto}, '
          '${DateFormat.MMMd(locale).add_jm().format(photo.at)}',
      checked: isChosen,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: isChosen ? colors.surface.selected : colors.surface.enabled,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedPadding(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : MotionDurations.short3,
                padding: EdgeInsets.all(isChosen ? tokens.spacing.step3 : 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    isChosen ? tokens.radii.xs : 0,
                  ),
                  child: Image(
                    image: photo.thumbnail,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => Icon(
                      LottiIcons.imageBroken,
                      color: colors.text.lowEmphasis,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.step2),
                  child: _Check(isChosen: isChosen),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ring on a photo, filled once it is chosen.
class _Check extends StatelessWidget {
  const new({required this.isChosen});

  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isChosen
            ? colors.interactive.enabled
            : dsTokensDark.colors.background.level01.withValues(alpha: 0.4),
        border: Border.all(
          color: isChosen
              ? colors.interactive.enabled
              : dsTokensDark.colors.text.highEmphasis,
          width: tokens.spacing.step1,
        ),
      ),
      child: SizedBox.square(
        dimension: tokens.spacing.step6,
        child: isChosen
            ? Icon(
                LottiIcons.confirm,
                size: tokens.spacing.step5,
                color: colors.text.onInteractiveAlert,
              )
            : null,
      ),
    );
  }
}
