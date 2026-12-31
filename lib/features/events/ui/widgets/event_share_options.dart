import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_tick_tile.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

/// What of an event is shared besides its photos and words.
class EventShareSwitches extends ConsumerWidget {
  const new({
    required this.eventId,
    required this.source,
    required this.choice,
    required this.canMap,
    super.key,
  });

  final String eventId;
  final EventShareSource source;
  final EventShareChoice choice;

  /// False when the map could not be loaded.
  final bool canMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final change = ref.read(eventShareChoiceProvider(eventId).notifier).change;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step5,
        vertical: tokens.spacing.step3,
      ),
      child: Column(
        spacing: tokens.spacing.step3,
        children: [
          if (source.report != null)
            SettingsSwitchRow(
              title: messages.eventShareReport,
              value: choice.hasReport,
              onChanged: (on) => change((it) => it.copyWith(hasReport: on)),
            ),
          if (source.items.any((item) => item.place != null))
            SettingsSwitchRow(
              title: messages.dailyOsNextPlanViewMap,
              subtitle: canMap ? null : messages.eventShareNoConnection,
              value: canMap && choice.hasMap,
              enabled: canMap,
              onChanged: (on) => change((it) => it.copyWith(hasMap: on)),
            ),
          if (source.people case final people?)
            SettingsSwitchRow(
              title: messages.eventsPeopleSection,
              subtitle: people,
              value: choice.hasPeople,
              onChanged: (on) => change((it) => it.copyWith(hasPeople: on)),
            ),
          SettingsSwitchRow(
            title: messages.eventShareCredit,
            value: choice.hasCredit,
            onChanged: (on) => change((it) => it.copyWith(hasCredit: on)),
          ),
        ],
      ),
    );
  }
}

/// How large a photo is that can be ticked.
const double _tile = 104;

/// A photo decoded for that once, which serves wherever it is small.
ImageProvider eventShareThumbnail(BuildContext context, String path) =>
    cappedFileImage(
      path,
      // It covers a square, so its long side is longer.
      size: _tile * 1.5,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );

/// One stop: its name, its photos and its words, each to be ticked.
class EventShareStopSection extends ConsumerWidget {
  const new({
    required this.eventId,
    required this.stop,
    required this.choice,
    required this.number,
    required this.onFrame,
    super.key,
  });

  final String eventId;
  final EventShareStop stop;
  final EventShareChoice choice;

  /// Its number in the summary, null while nothing of it is in or if it was
  /// recorded after the event.
  final int? number;

  /// Lets the user choose what is seen of a photo.
  final ValueChanged<EventShareItem> onFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final controller = ref.read(eventShareChoiceProvider(eventId).notifier);
    final edge = tokens.spacing.step5;
    final photos = stop.photos.toList();
    final open = {for (final photo in stop.openPhotos) photo.id};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: edge),
          child: Row(
            spacing: tokens.spacing.step3,
            children: [
              if (!stop.isAfterEvent) _Number(number),
              Expanded(
                child: _StopName(
                  key: ValueKey(stop.id),
                  name: choice.names[stop.id] ?? '',
                  time: stop.timeLabel,
                  onChanged: (name) => controller.name(stop.id, name),
                ),
              ),
              Text(
                stop.timeLabel,
                style: tokens.typography.styles.others.caption.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
              if (open.length > 1)
                DesignSystemButton(
                  label: choice.photos.containsAll(open)
                      ? messages.eventShareNone
                      : messages.eventShareAll,
                  variant: DesignSystemButtonVariant.tertiary,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: () => controller.toggleAll(stop),
                ),
            ],
          ),
        ),
        if (photos.isNotEmpty)
          SizedBox(
            height: _tile + tokens.spacing.step3,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(
                left: edge,
                right: edge,
                top: tokens.spacing.step3,
              ),
              itemCount: photos.length,
              separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.step2),
              itemBuilder: (context, index) {
                final photo = photos[index];
                return SizedBox.square(
                  dimension: _tile,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      EventPhotoTickTile(
                        image: eventShareThumbnail(context, photo.photoPath!),
                        label: [
                          messages.eventsTimelinePhoto,
                          photo.timeLabel,
                          if (photo.isPrivate) messages.privateLabel,
                        ].join(', '),
                        isChosen: choice.photos.contains(photo.id),
                        onTap: () => controller.togglePhoto(photo.id),
                        badge: photo.isPrivate
                            ? EventOverlayPill(label: messages.privateLabel)
                            : null,
                      ),
                      if (choice.photos.contains(photo.id))
                        _FrameButton(
                          onPressed: () => onFrame(photo),
                          isFramed:
                              choice.crops.containsKey(photo.id) ||
                              choice.details.containsKey(photo.id),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        for (final photo in photos)
          if (photo.caption case final caption?
              when choice.photos.contains(photo.id))
            _Words(
              text: caption,
              photo: photo,
              isPrivate: false,
              isChosen: choice.captions.contains(photo.id),
              onTap: () => controller.toggleCaption(photo.id),
            ),
        for (final item in stop.items)
          if (item.text case final text?)
            _Words(
              text: text,
              isPrivate: item.isPrivate,
              isChosen: choice.texts.contains(item.id),
              onTap: () => controller.toggleText(item.id),
            ),
      ],
    );
  }
}

/// Opens a ticked photo to zoom into it or to crop it, and tells by its colour
/// that this is so.
class _FrameButton extends StatelessWidget {
  const new({required this.onPressed, required this.isFramed});

  final VoidCallback onPressed;
  final bool isFramed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    return Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: IconButton(
        tooltip: context.messages.eventShareFramePhoto,
        isSelected: isFramed,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        // The disc is as large as the ring over it, and the target larger.
        icon: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFramed
                ? colors.interactive.enabled
                : PhotoScrim.color.withValues(
                    alpha: EventOverlayPill.fillAlpha,
                  ),
          ),
          child: SizedBox.square(
            dimension: tokens.spacing.step7,
            child: Icon(
              LottiIcons.framePhoto,
              size: IconSizes.s,
              color: isFramed
                  ? colors.text.onInteractiveAlert
                  : PhotoNeutralGlass.glyph,
            ),
          ),
        ),
      ),
    );
  }
}

/// The number a stop has on the map and over its photos.
class _Number extends StatelessWidget {
  const new(this.number);

  final int? number;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    return Container(
      constraints: BoxConstraints(
        minWidth: tokens.spacing.step6,
        minHeight: tokens.spacing.step6,
      ),
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
      decoration: BoxDecoration(
        color: number == null
            ? colors.surface.enabled
            : colors.interactive.enabled,
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          number == null ? '–' : '$number',
          style: tokens.typography.styles.others.caption.copyWith(
            color: number == null
                ? colors.text.mediumEmphasis
                : colors.text.onInteractiveAlert,
            fontWeight: tokens.typography.weight.semiBold,
          ),
        ),
      ),
    );
  }
}

/// Lotti does not know what a place is called, so the user can say it.
class _StopName extends StatefulWidget {
  const new({
    required this.name,
    required this.time,
    required this.onChanged,
    super.key,
  });

  final String name;
  final String time;
  final ValueChanged<String> onChanged;

  @override
  State<_StopName> createState() => _StopNameState();
}

class _StopNameState extends State<_StopName> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final style = tokens.typography.styles.subtitle.subtitle1;
    UnderlineInputBorder line(Color color) =>
        UnderlineInputBorder(borderSide: BorderSide(color: color));
    return Semantics(
      label: context.messages.eventShareNameStopAt(widget.time),
      child: TextField(
        controller: _controller,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        style: style.copyWith(color: colors.text.highEmphasis),
        cursorColor: colors.text.mediumEmphasis,
        decoration: InputDecoration(
          hintText: context.messages.eventShareNameStop,
          hintStyle: tokens.typography.styles.body.bodyMedium.copyWith(
            color: colors.text.lowEmphasis,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
          enabledBorder: line(colors.decorative.level01),
          focusedBorder: line(colors.interactive.enabled),
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}

/// What the user wrote or said, or what is on a [photo]. All of it is there to
/// read, because all of it is shared.
class _Words extends StatelessWidget {
  const new({
    required this.text,
    required this.isPrivate,
    required this.isChosen,
    required this.onTap,
    this.photo,
  });

  final String text;
  final EventShareItem? photo;
  final bool isPrivate;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final styles = tokens.typography.styles;
    return Semantics(
      container: true,
      checked: isChosen,
      label: [
        if (photo != null) context.messages.eventsTimelinePhoto,
        if (isPrivate) context.messages.privateLabel,
        text,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step5,
            vertical: tokens.spacing.step3,
          ),
          child: Row(
            spacing: tokens.spacing.step3,
            children: [
              ExcludeFocus(
                child: IgnorePointer(
                  child: DesignSystemCheckbox(
                    value: isChosen,
                    semanticsLabel: text,
                    onChanged: (_) {},
                  ),
                ),
              ),
              if (photo?.photoPath case final path?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(tokens.radii.xs),
                  child: Image(
                    image: eventShareThumbnail(context, path),
                    width: tokens.spacing.step9,
                    height: tokens.spacing.step9,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: styles.body.bodyMedium.copyWith(
                        color: isChosen
                            ? colors.text.highEmphasis
                            : colors.text.mediumEmphasis,
                      ),
                    ),
                    if (isPrivate)
                      Text(
                        context.messages.privateLabel,
                        style: styles.others.caption.copyWith(
                          color: colors.text.mediumEmphasis,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
