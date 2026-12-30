import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/state/moment_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_draft_parts.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/modal/sticky_action_bar_clearance.dart';
import 'package:material_ui/material_ui.dart';

/// The "Add" sheet's row that opens Apple's Journaling Suggestions.
class PickMomentItem extends StatelessWidget {
  const new({this.categoryId, super.key});

  final String? categoryId;

  @override
  Widget build(BuildContext context) => DsActionRow(
    tone: DsActionRowTone.accent,
    icon: LottiIcons.bookmark,
    title: context.messages.momentPick,
    subtitle: context.messages.momentPickHint,
    trailing: DsActionRowTrailing.chevron,
    onTap: () async {
      // The sheet goes, and the picker takes as long as the user does.
      final app = Navigator.of(context, rootNavigator: true).context;
      Navigator.of(context).pop();
      await pickMoment(app, categoryId: categoryId);
    },
  );
}

/// The events feature's row for `JournalDetailSlots.momentAction`: null where
/// the device has no suggestions.
Widget? pickMomentAction(WidgetRef ref, String? categoryId) =>
    ref.watch(momentsSupportedProvider).value ?? false
    ? PickMomentItem(categoryId: categoryId)
    : null;

/// Opens Apple's picker, and the draft of what is picked in it. Without a choice
/// nothing happens. With [suggestion] it opens at the moment of a notification.
Future<void> pickMoment(
  BuildContext context, {
  String? categoryId,
  String? suggestion,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final AppleMoment? moment;
  try {
    moment = await container
        .read(appleMomentsProvider)
        .pick(suggestion: suggestion);
  } on Object {
    if (context.mounted) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.momentPickFailed,
      );
    }
    return;
  }
  if (moment == null || !context.mounted) return;
  final isDraft = await container
      .read(momentControllerProvider.notifier)
      .start(moment, context.messages, categoryId: categoryId);
  if (isDraft && context.mounted) await showMomentSheet(context);
}

/// Opens the draft of the picked moment. What was saved is opened, and what was
/// not can be reopened.
Future<void> showMomentSheet(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(momentControllerProvider.notifier);
  final draft = container.read(momentControllerProvider);
  if (draft == null) return;
  final isQuestion = draft.isQuestion;
  final clearance = StickyActionBarClearance();
  controller.isShown = true;
  await ModalUtils.showSinglePageModal<void>(
    context: context,
    title: isQuestion
        ? context.messages.momentQuestionTitle
        : context.messages.timeTunnelMakeEvent,
    stickyActionBar: clearance.bar(const MomentSaveBar()),
    builder: (_) => clearance.content(
      isQuestion ? const MomentQuestionForm() : const MomentEventForm(),
    ),
  );
  controller.isShown = false;
  final saved = await controller.finished();
  if (!context.mounted) return;
  final messages = context.messages;
  if (saved == null) {
    context.showToast(
      tone: DesignSystemToastTone.warning,
      title: isQuestion
          ? messages.momentAnswerNotSaved
          : messages.momentNotSaved,
      duration: const Duration(seconds: 10),
      replaceCurrent: true,
      action: ToastAction(
        label: messages.momentReopen,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          showMomentSheet(context);
        },
      ),
    );
    return;
  }
  beamToNamed(saved.route);
  for (final missing in [
    if (saved.missingPhotos > 0)
      messages.momentMissingPictures(saved.missingPhotos),
    if (saved.missingPeople > 0)
      messages.momentMissingPeople(saved.missingPeople),
  ]) {
    context.showToast(tone: DesignSystemToastTone.warning, title: missing);
  }
}

/// The body of [showMomentSheet] for a moment that becomes an event.
class MomentEventForm extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MomentEventForm> createState() => _MomentEventFormState();
}

class _MomentEventFormState extends ConsumerState<MomentEventForm> {
  /// The draft as shown last: it is gone once it is saved, before the sheet is.
  late MomentDraft _draft;
  late final _title = TextEditingController(text: _draft.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _change(MomentDraft draft) =>
      ref.read(momentControllerProvider.notifier).change(draft);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final draft = _draft = ref.watch(momentControllerProvider) ?? _draft;
    final moment = draft.moment;
    final span = draft.span;
    final isAhead = span.from.isAfter(clock.now());
    return IgnorePointer(
      ignoring: draft.isSaving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.sectionGap,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step3,
            children: [
              EventDraftTitle(
                key: const ValueKey('momentTitle'),
                controller: _title,
                hint: moment.title,
                enabled: !draft.isSaving,
                onChanged: (title) => _change(draft.copyWith(title: title)),
              ),
              EventDraftWhen(
                when: eventWhenLabel(
                  span.from,
                  end: span.to,
                  locale: Localizations.localeOf(context).toString(),
                  formatTime: (time) =>
                      TimeOfDay.fromDateTime(time).format(context),
                ),
                categoryId: draft.categoryId,
                onCategory: (id) => _change(draft.copyWith(category: (id: id))),
              ),
            ],
          ),
          if (draft.photos.isNotEmpty || moment.missingPhotos > 0)
            _Section(
              title: moment.photos.any((it) => it.isVideo)
                  ? messages.momentPicturesTitle
                  : messages.eventsPhotosSection,
              children: [
                if (draft.photos.isNotEmpty)
                  Wrap(
                    spacing: tokens.spacing.step2,
                    runSpacing: tokens.spacing.step2,
                    children: [
                      for (final (index, photo) in draft.photos.indexed)
                        _Photo(
                          key: ValueKey(photo.path),
                          photo: photo,
                          number: index + 1,
                          onRemove: () => _change(
                            draft.copyWith(
                              photos: [...draft.photos]..remove(photo),
                            ),
                          ),
                        ),
                    ],
                  ),
                if (moment.missingPhotos > 0)
                  EventDraftError(
                    messages.momentMissingPictures(moment.missingPhotos),
                  ),
              ],
            ),
          if (draft.hasPlace)
            Row(
              spacing: tokens.spacing.step3,
              children: [
                Icon(
                  LottiIcons.location,
                  size: IconSizes.s,
                  color: tokens.colors.interactive.enabled,
                ),
                Expanded(
                  child: Text(
                    moment.places.isEmpty
                        ? messages.momentPlaceOnMap
                        : moment.places.join(', '),
                    style: tokens.typography.styles.body.bodyMedium.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                ),
                DesignSystemIconAction(
                  icon: LottiIcons.close,
                  tooltip: messages.momentPlaceRemove,
                  onPressed: () => _change(draft.copyWith(hasPlace: false)),
                ),
              ],
            ),
          if (draft.known.isNotEmpty)
            _Section(
              title: isAhead
                  ? messages.momentWhoIsComing
                  : messages.eventsPeoplePickerTitle,
              children: [
                Wrap(
                  spacing: tokens.spacing.step2,
                  runSpacing: tokens.spacing.step2,
                  children: [
                    for (final person in draft.known)
                      _personChip(
                        draft,
                        id: person.meta.id,
                        name: person.data.title,
                        avatar: PersonaAvatar(
                          initial: personaInitial(person.data.title),
                          id: person.meta.id,
                          imageId: person.data.avatarImageId,
                          crop: person.data.avatarCrop,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          DesignSystemTextarea(
            key: const ValueKey('momentNotes'),
            label: messages.momentNotesLabel,
            enabled: !draft.isSaving,
            initialValue: draft.notes,
            growWithContent: true,
            onChanged: (notes) => _change(draft.copyWith(notes: notes)),
          ),
        ],
      ),
    );
  }

  Widget _personChip(
    MomentDraft draft, {
    required String id,
    required String name,
    required Widget avatar,
  }) => DesignSystemChip(
    key: ValueKey('momentPerson-$id'),
    label: name,
    avatar: FittedBox(child: avatar),
    outlined: true,
    selected: draft.personIds.contains(id),
    size: DesignSystemChipSize.pillTouch,
    onPressed: () {
      final ids = {...draft.personIds};
      if (!ids.remove(id)) ids.add(id);
      _change(draft.copyWith(personIds: ids));
    },
  );
}

/// The body of [showMomentSheet] for one of Apple's questions.
class MomentQuestionForm extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MomentQuestionForm> createState() => _MomentQuestionFormState();
}

class _MomentQuestionFormState extends ConsumerState<MomentQuestionForm> {
  late MomentDraft _draft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final draft = _draft = ref.watch(momentControllerProvider) ?? _draft;
    return IgnorePointer(
      ignoring: draft.isSaving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.step5,
        children: [
          Text(
            draft.moment.question!,
            style: tokens.typography.styles.heading.heading3.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          DesignSystemTextarea(
            key: const ValueKey('momentAnswer'),
            semanticsLabel: messages.momentAnswerLabel,
            hintText: messages.momentAnswerHint,
            enabled: !draft.isSaving,
            initialValue: draft.notes,
            minLines: 8,
            growWithContent: true,
            onChanged: (notes) => ref
                .read(momentControllerProvider.notifier)
                .change(draft.copyWith(notes: notes)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          title,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        ...children,
      ],
    );
  }
}

/// A photo or video of the moment, with a button in its corner that leaves it out.
class _Photo extends StatelessWidget {
  const new({
    required this.photo,
    required this.number,
    required this.onRemove,
    super.key,
  });

  final MomentPhoto photo;
  final int number;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final extent = tokens.spacing.step12;
    final radius = BorderRadius.circular(tokens.radii.s);
    return SizedBox.square(
      dimension: extent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: radius,
            child: photo.isVideo
                ? _VideoPicture(photo.path)
                : _picture(
                    photo.path,
                    orElse: ColoredBox(
                      color: tokens.colors.surface.enabled,
                      child: Icon(
                        LottiIcons.imageBroken,
                        color: tokens.colors.text.lowEmphasis,
                      ),
                    ),
                  ),
          ),
          Align(
            alignment: AlignmentDirectional.topEnd,
            child: Semantics(
              button: true,
              label: photo.isVideo
                  ? context.messages.momentVideoRemove(number)
                  : context.messages.momentPhotoRemove(number),
              excludeSemantics: true,
              onTap: onRemove,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: SizedBox.square(
                  dimension: tokens.spacing.step9,
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Container(
                      margin: EdgeInsets.all(tokens.spacing.step2),
                      padding: EdgeInsets.all(tokens.spacing.step2),
                      decoration: BoxDecoration(
                        color: PhotoScrim.color.withValues(
                          alpha: EventOverlayPill.fillAlpha,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LottiIcons.close,
                        size: IconSizes.xs,
                        color: PhotoNeutralGlass.glyph,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _picture(String path, {required Widget orElse}) => Image.file(
  File(path),
  fit: BoxFit.cover,
  cacheWidth: 384,
  excludeFromSemantics: true,
  errorBuilder: (_, _, _) => orElse,
);

/// The preview picture of a video of the draft, made when it is first shown.
class _VideoPicture extends ConsumerStatefulWidget {
  const new(this.path);

  final String path;

  @override
  ConsumerState<_VideoPicture> createState() => _VideoPictureState();
}

class _VideoPictureState extends ConsumerState<_VideoPicture> {
  late final Future<void> _made = _make(
    ref.read(videoPosterMakerProvider),
    widget.path,
  );

  static Future<void> _make(
    Future<void> Function(String path) make,
    String path,
  ) async {
    await make(path);
    // The draft can have ended meanwhile, and its copies with it.
    final picture = File(videoPosterPath(path));
    if (!File(path).existsSync() && picture.existsSync()) picture.deleteSync();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: context.designTokens.colors.background.level03),
      FutureBuilder(
        future: _made,
        builder: (_, made) => made.connectionState == ConnectionState.done
            ? _picture(
                videoPosterPath(widget.path),
                orElse: const SizedBox.shrink(),
              )
            : const SizedBox.shrink(),
      ),
      const Center(child: VideoPlayMark(size: IconSizes.s)),
    ],
  );
}

/// Saves the moment, and says how far that is.
class MomentSaveBar extends ConsumerWidget {
  const new({super.key});

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(momentControllerProvider.notifier)
        .save(context.messages);
    // It can have been closed meanwhile; what is under it stays.
    if (saved == null || !context.mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final draft = ref.watch(momentControllerProvider);
    final isQuestion = draft?.isQuestion ?? false;
    final count = draft?.photos.length ?? 0;
    final hasVideo = draft?.hasVideo ?? false;
    final number = draft?.savingPhoto ?? 0;
    return EventDraftSaveBar(
      key: const ValueKey('momentSave'),
      label: isQuestion
          ? messages.momentAnswerSave
          : number > 0
          ? hasVideo
                ? messages.momentSaving(number, count)
                : messages.eventsFromPostSaving(number, count)
          : messages.eventsFromPostSave(hasVideo ? 0 : count),
      error: !(draft?.hasFailed ?? false)
          ? null
          : isQuestion
          ? messages.saveFailedRetry
          : messages.eventsFromPostFailed,
      // Until the sheet is gone, as the draft is already.
      isSaving: draft?.isSaving ?? true,
      onSave: draft?.canSave ?? false ? () => _save(context, ref) : null,
    );
  }
}
