import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_frame.dart';
import 'package:lotti/features/events/ui/widgets/event_share_options.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What the user asked for, as one card: a row for each change, which can be
/// taken off and put back. The pages beside it show it already.
class EventShareProposal extends ConsumerWidget {
  const new({
    required this.eventId,
    required this.source,
    required this.choice,
    required this.said,
    super.key,
  });

  final String eventId;
  final EventShareSource source;
  final EventShareChoice choice;

  /// The user's own words, to hold what is proposed against.
  final String said;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    // What the control of a row leaves of it.
    final gutter = tokens.spacing.step5 - tokens.spacing.step2;
    final rows = ref.watch(eventShareDirectorProvider(eventId)).rows;
    final director = ref.read(eventShareDirectorProvider(eventId).notifier);
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.step5),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: tokens.colors.background.level02,
          borderRadius: BorderRadius.circular(tokens.radii.l),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radii.l),
          border: Border.all(color: tokens.colors.decorative.level01),
        ),
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spacing.step5,
          tokens.spacing.step5,
          // The control of a row carries the rest of the gutter.
          tokens.spacing.step2,
          tokens.spacing.step3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                context.messages.eventShareProposal(
                  rows.where((row) => row.isOn).length,
                ),
                style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(end: gutter),
              child: Text(
                '“$said”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
            SizedBox(height: tokens.spacing.step2),
            for (final (index, row) in rows.indexed) ...[
              if (index > 0)
                Divider(
                  height: BorderWidths.hairline,
                  thickness: BorderWidths.hairline,
                  endIndent: gutter,
                  color: tokens.colors.decorative.level01,
                ),
              _Row(
                row: row,
                source: source,
                choice: choice,
                onToggle: () => director.toggle(index),
                onPick: (id) => director.pick(index, id, source),
                onFrame: () => _frame(context, ref, index, row),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _frame(
    BuildContext context,
    WidgetRef ref,
    int index,
    EventShareRow row,
  ) async {
    final edit = row.edit as FramePhoto;
    final before = edit.window;
    final framed = await EventPhotoFrame.show(
      context,
      EventPhotoFrame(
        path: _photo(source, edit.id)!.photoPath!,
        read: ref.read(eventPhotoReaderProvider),
        title: _titleOf(context.messages, edit, source, choice),
        isCrop: edit.isCrop,
        crop: (edit.isCrop ? before : null) ?? choice.crops[edit.id],
        detail: before ?? choice.details[edit.id],
        canUnframe: false,
      ),
    );
    if (framed?.window case final window? when context.mounted) {
      ref
          .read(eventShareDirectorProvider(eventId).notifier)
          .draw(index, window);
    }
  }
}

EventShareItem? _photo(EventShareSource source, String id) =>
    source.items.firstWhereOrNull(
      (item) => item.id == id && item.photoPath != null,
    );

class _Row extends StatelessWidget {
  const new({
    required this.row,
    required this.source,
    required this.choice,
    required this.onToggle,
    required this.onPick,
    required this.onFrame,
  });

  final EventShareRow row;
  final EventShareSource source;
  final EventShareChoice choice;
  final VoidCallback onToggle;
  final ValueChanged<String> onPick;
  final VoidCallback onFrame;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final styles = tokens.typography.styles;
    final messages = context.messages;
    final EventShareRow(:edit, :isOn, :caution) = row;
    final title = _titleOf(messages, edit, source, choice);
    final said = _wordsOf(messages, edit);
    final note = switch (caution) {
      null => null,
      EventShareCaution.spoken => messages.eventShareNotWritten,
      EventShareCaution.afterEvent => messages.eventShareAfterEvent,
      EventShareCaution.people => source.people,
    };
    final photo = switch (edit) {
      TickPhotos(:final ids) => _photo(source, ids.first),
      FramePhoto(:final id) ||
      ShowWhole(:final id) ||
      ShowCaption(:final id) => _photo(source, id),
      MoveStop(:final id) =>
        source.stops.firstWhere((stop) => stop.id == id).photos.firstOrNull,
      _ => null,
    };
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step3,
        children: [
          Row(
            spacing: tokens.spacing.step4,
            children: [
              if (photo != null)
                Opacity(
                  opacity: isOn ? 1 : 0.4,
                  child: _Thumbnail(photo),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: styles.subtitle.subtitle2.copyWith(
                        color: isOn
                            ? colors.text.highEmphasis
                            : colors.text.mediumEmphasis,
                      ),
                    ),
                    if (said != null)
                      Text(
                        said,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: styles.body.bodySmall.copyWith(
                          color: colors.text.mediumEmphasis,
                        ),
                      ),
                    if (note != null)
                      Text(
                        note,
                        style: styles.others.caption.copyWith(
                          color: colors.alert.warning.ink,
                        ),
                      ),
                  ],
                ),
              ),
              if (isOn)
                DesignSystemIconAction(
                  icon: LottiIcons.close,
                  tooltip: messages.dailyOsPlanCardRemove(title),
                  onPressed: onToggle,
                )
              else
                DesignSystemButton(
                  label: messages.multiSelectAddButton,
                  semanticsLabel:
                      '${messages.multiSelectAddButton}: ${said ?? title}',
                  variant: DesignSystemButtonVariant.tertiary,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: onToggle,
                ),
            ],
          ),
          if (isOn)
            if (edit case FramePhoto(:final window))
              Padding(
                // Under what the row says, beside its photo.
                padding: EdgeInsetsDirectional.only(
                  start:
                      tokens.spacing.step9 +
                      tokens.spacing.step4 -
                      // Without a ground its own padding is seen as an indent.
                      (window == null ? 0 : tokens.spacing.step3),
                ),
                child: DesignSystemButton(
                  label: window == null
                      ? messages.eventShareChooseSpot
                      : messages.eventShareChangeSpot,
                  variant: window == null
                      ? DesignSystemButtonVariant.primary
                      : DesignSystemButtonVariant.tertiary,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: onFrame,
                ),
              ),
          if (isOn)
            if (edit case AskWhichPhoto(:final candidates))
              Wrap(
                spacing: tokens.spacing.step3,
                runSpacing: tokens.spacing.step3,
                children: [
                  for (final id in candidates)
                    if (_photo(source, id) case final photo?)
                      Semantics(
                        button: true,
                        label:
                            '${messages.eventsTimelinePhoto}, '
                            '${photo.timeLabel}',
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            onTap: () => onPick(id),
                            child: _Thumbnail(photo, isLarge: true),
                          ),
                        ),
                      ),
                ],
              ),
        ],
      ),
    );
  }

  /// The words that come or go, for the user to see which they are.
  String? _wordsOf(AppLocalizations messages, EventShareEdit edit) =>
      switch (edit) {
        TickTexts(:final ids) when ids.length == 1 =>
          source.items.firstWhereOrNull((it) => it.id == ids.single)?.text,
        ShowCaption(:final id, on: true) => _photo(source, id)?.caption,
        // What is to be done with it.
        AskWhichPhoto(:final candidates, :final then) => _titleOf(
          messages,
          then(candidates.first),
          source,
          choice,
        ),
        _ => null,
      };
}

String _stop(String id, EventShareSource source, EventShareChoice choice) {
  final name = choice.names[id]?.trim() ?? '';
  return name.isNotEmpty
      ? name
      : source.stops.firstWhere((stop) => stop.id == id).timeLabel;
}

String _titleOf(
  AppLocalizations messages,
  EventShareEdit edit,
  EventShareSource source,
  EventShareChoice choice,
) => switch (edit) {
  TickPhotos(:final ids, on: true) => messages.eventShareAddPhotos(
    ids.length,
  ),
  TickPhotos(:final ids) => messages.eventShareRemovePhotos(ids.length),
  TickTexts(:final ids, on: true) => messages.eventShareAddTexts(
    ids.length,
  ),
  TickTexts(:final ids) => messages.eventShareRemoveTexts(ids.length),
  ShowMap(on: true) => messages.eventShareShowMap,
  ShowMap() => messages.eventShareHideMap,
  ShowReport(on: true) => messages.eventShareShowReport,
  ShowReport() => messages.eventShareHideReport,
  ShowPeople(on: true) => messages.eventShareShowPeople,
  ShowPeople() => messages.eventShareHidePeople,
  FramePhoto(isCrop: true, name: '') => messages.eventShareCrop,
  FramePhoto(isCrop: true, :final name) => messages.eventShareCropTo(
    name,
  ),
  FramePhoto(name: '') => messages.eventShareZoomIn,
  FramePhoto(:final name) => messages.eventShareZoomInOn(name),
  ShowWhole() => messages.eventShareWholePhoto,
  ShowCaption(on: true) => messages.eventShareAddCaption,
  ShowCaption() => messages.eventShareRemoveCaption,
  MoveStop(:final id, before: final before?)
      when before == choice.ordered(source.stops).first.id =>
    messages.eventShareMoveFirst(_stop(id, source, choice)),
  MoveStop(:final id, before: final before?) => messages.eventShareMoveBefore(
    _stop(id, source, choice),
    _stop(before, source, choice),
  ),
  MoveStop(:final id) => messages.eventShareMoveLast(_stop(id, source, choice)),
  AskWhichPhoto() => messages.eventShareWhichPhoto,
};

class _Thumbnail extends StatelessWidget {
  const new(this.photo, {this.isLarge = false});

  final EventShareItem photo;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final side = isLarge ? tokens.spacing.step11 : tokens.spacing.step9;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radii.xs),
      child: Image(
        image: eventShareThumbnail(context, photo.photoPath!),
        width: side,
        height: side,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => SizedBox.square(
          dimension: side,
          child: const Icon(LottiIcons.imageBroken),
        ),
      ),
    );
  }
}
