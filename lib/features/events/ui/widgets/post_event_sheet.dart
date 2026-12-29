import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/post_event_days.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/features/events/ui/widgets/post_event_photos.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/speech/state/app_settings_opener.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_failure.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/modal/sticky_action_bar_clearance.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the sheet that makes an event of [post]: its name, photos from those
/// days and what the user says about it. Answers the id of the event, or null when
/// the sheet was closed without one. What was chosen by then is kept.
Future<String?> showPostEventSheet(
  BuildContext context,
  SocialPostEntry post,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(
    postEventControllerProvider(post.meta.id).notifier,
  );
  final clearance = StickyActionBarClearance();
  await ModalUtils.showSinglePageModal<void>(
    context: context,
    hasTopBarLayer: false,
    padding: EdgeInsets.all(context.designTokens.spacing.step5),
    stickyActionBar: clearance.bar(PostEventSaveBar(post: post)),
    builder: (_) => clearance.content(PostEventForm(post: post)),
  );
  // A recording that still runs goes on on the recording strip.
  container
      .read(audioRecorderControllerProvider.notifier)
      .setInlineHostVisible(visible: false);
  final made = await controller.finished();
  if (made == null) return null;
  if (made.missingPhotos > 0 && context.mounted) {
    context.showToast(
      tone: DesignSystemToastTone.warning,
      title: context.messages.eventsFromPostMissing(made.missingPhotos),
    );
  }
  return made.event.meta.id;
}

/// The name for the event unless the user gives it another one.
String _suggestedTitle(
  BuildContext context,
  WidgetRef ref,
  SocialPostEntry post,
) => suggestedEventTitle(
  town: _townOf(ref, post),
  place: post.data.place,
  text: post.entryText?.plainText,
  title: post.data.title,
  otherwise: post.data.platformName(context.messages),
);

String? _townOf(WidgetRef ref, SocialPostEntry post) =>
    switch (post.geolocation) {
      final place? => ref.watch(townOfPostProvider(place)).value,
      null => null,
    };

/// The body of [showPostEventSheet].
class PostEventForm extends ConsumerStatefulWidget {
  const new({required this.post, super.key});

  final SocialPostEntry post;

  @override
  ConsumerState<PostEventForm> createState() => _PostEventFormState();
}

class _PostEventFormState extends ConsumerState<PostEventForm> {
  final _title = TextEditingController();

  /// Whether the recorder is open, here or since before the sheet was closed.
  late bool _isRecording;

  /// Why the last recording is not there.
  String? _voiceError;

  @override
  void initState() {
    super.initState();
    _isRecording = ref
        .read(audioRecorderControllerProvider)
        .isActiveSessionFor(widget.post.meta.id);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickCategory(String? current) async {
    final picked = await showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: current,
    );
    if (!mounted) return;
    final id = switch (picked) {
      CategoryPicked(:final category) => category.id,
      _ when picked.isExplicitClear => null,
      _ => current,
    };
    if (id == current) return;
    final provider = postEventControllerProvider(widget.post.meta.id);
    ref
        .read(provider.notifier)
        .change(ref.read(provider).copyWith(category: (id: id)));
  }

  Future<void> _recordingFailed(InlineRecordingFailure failure) async {
    final messages = context.messages;
    setState(() {
      _isRecording = false;
      _voiceError = switch (failure) {
        InlineRecordingFailure.startFailed =>
          messages.checkInRecordingFailedTitle,
        InlineRecordingFailure.notSaved =>
          messages.checkInRecordingNotSavedTitle,
        InlineRecordingFailure.microphoneDenied ||
        InlineRecordingFailure.recorderBusy => null,
      };
    });
    // The other two ask something, which shows over the sheet.
    if (_voiceError != null) return;
    await showRecordingFailure(
      context,
      failure,
      onOpenSettings: ref.read(appSettingsOpenerProvider),
      onStopRunning: ref.read(recordingSessionProvider).stop,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final styles = tokens.typography.styles;
    final post = widget.post;
    final provider = postEventControllerProvider(post.meta.id);
    final draft = ref.watch(provider);
    final suggested = _suggestedTitle(context, ref, post);
    // The town can come in after the sheet is there.
    if (draft.title == null && _title.text != suggested && !draft.isSaving) {
      _title.text = suggested;
    } else if (draft.title case final typed? when _title.text.isEmpty) {
      _title.text = typed;
    }
    final span = eventSpan(post.meta.dateFrom.toLocal(), [
      for (final photo in draft.photos.values) photo.at,
    ]);
    final linked = ref.watch(
      resolvedOutgoingLinkedEntriesProvider(post.meta.id),
    );
    final notes = linked.whereType<JournalAudio>().toList()
      ..sort((a, b) => a.meta.dateFrom.compareTo(b.meta.dateFrom));
    final categoryId = draft.category == null
        ? post.meta.categoryId
        : draft.category!.id;
    final category = categoryId == null
        ? null
        : ref.watch(entitiesCacheServiceProvider)?.getCategoryById(categoryId);
    final caption = styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );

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
              _Source(post: post, linked: linked),
              TextField(
                key: const ValueKey('postEventTitle'),
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                style: styles.heading.heading3.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
                cursorColor: tokens.colors.text.mediumEmphasis,
                decoration: InputDecoration(
                  hintText: suggested,
                  hintStyle: styles.heading.heading3.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: tokens.spacing.step3,
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: tokens.colors.decorative.level02,
                    ),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: tokens.colors.interactive.enabled,
                    ),
                  ),
                ),
                onChanged: (title) => ref
                    .read(provider.notifier)
                    .change(ref.read(provider).copyWith(title: title)),
              ),
              Row(
                spacing: tokens.spacing.step3,
                children: [
                  Expanded(
                    child: Text(
                      eventDaysLabel(
                        span.from,
                        span.to,
                        locale: Localizations.localeOf(context).toString(),
                      ),
                      style: caption,
                    ),
                  ),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: DesignSystemChip(
                        label:
                            category?.name ??
                            messages.taskCategoryUnassignedLabel,
                        leadingIcon: LottiIcons.category,
                        mutedLabel: category == null,
                        size: DesignSystemChipSize.pillTouch,
                        onPressed: () => _pickCategory(categoryId),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (ref.watch(photoLibraryProvider) != null)
            PostEventPhotos(post: post, town: _townOf(ref, post)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step3,
            children: [
              Text(
                messages.timeTunnelOwnWords,
                style: styles.subtitle.subtitle2.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              for (final note in notes) ...[
                RecordingPlayback(
                  note,
                  key: ValueKey(note.meta.id),
                  label:
                      '${messages.eventsVoiceNote} · '
                      '${formatElapsed(note.data.duration)}',
                ),
                if (note.entryText?.plainText.trim() case final words?
                    when words.isNotEmpty)
                  FoldedWords(id: note.meta.id, words: words),
              ],
              if (_isRecording)
                InlineRecorder(
                  linkedId: post.meta.id,
                  categoryId: categoryId,
                  showStatus: true,
                  onRecorded: (_, _) => setState(() => _isRecording = false),
                  onDiscarded: () => setState(() => _isRecording = false),
                  onFailed: _recordingFailed,
                )
              else
                DesignSystemButton(
                  key: const ValueKey('postEventSpeak'),
                  label: notes.isEmpty
                      ? messages.eventsFromPostTell
                      : messages.eventsFromPostSayMore,
                  leadingIcon: LottiIcons.mic,
                  variant: DesignSystemButtonVariant.outlined,
                  size: DesignSystemButtonSize.large,
                  fullWidth: true,
                  onPressed: () => setState(() {
                    _isRecording = true;
                    _voiceError = null;
                  }),
                ),
              if (_voiceError case final error?) _ErrorLine(error),
            ],
          ),
        ],
      ),
    );
  }
}

/// The post as it was imported, so it is clear what the event is made of.
class _Source extends StatelessWidget {
  const new({required this.post, required this.linked});

  final SocialPostEntry post;
  final List<JournalEntity> linked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final media = post.data.mediaIds;
    final photo = linked
        .whereType<JournalImage>()
        .where((image) => media.contains(image.meta.id))
        .firstOrNull;
    final words = post.entryText?.plainText.trim() ?? '';
    final line =
        '${post.data.whereabouts(context.messages)} · '
        '${DateFormat.yMMMd(
          Localizations.localeOf(context).toString(),
        ).format(post.meta.dateFrom.toLocal())}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step4,
      children: [
        if (photo != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radii.s),
            child: Image.file(
              File(getFullImagePath(photo)),
              width: tokens.spacing.step10,
              height: tokens.spacing.step10,
              cacheWidth: 256,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        Expanded(
          child: Semantics(
            header: true,
            namesRoute: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.spacing.step1,
              children: [
                Text(
                  line,
                  style: styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
                if (words.isNotEmpty)
                  Text(
                    words,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: styles.body.bodyMedium.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
              ],
            ),
          ),
        ),
        // The sheet's close button is over this.
        SizedBox(width: tokens.spacing.step8),
      ],
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.alert.error.defaultColor,
        ),
      ),
    );
  }
}

/// Saves the event, and says how far that is.
class PostEventSaveBar extends ConsumerWidget {
  const new({required this.post, super.key});

  final SocialPostEntry post;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    String suggested,
  ) async {
    final made = await ref
        .read(postEventControllerProvider(post.meta.id).notifier)
        .save(post, suggestedTitle: suggested);
    // It can have been closed meanwhile; what is under it stays.
    if (made == null || !context.mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final draft = ref.watch(postEventControllerProvider(post.meta.id));
    final suggested = _suggestedTitle(context, ref, post);
    final count = draft.photos.length;
    final number = draft.savingPhoto ?? 0;
    return DesignSystemModalActionBar(
      glass: true,
      padding: EdgeInsets.all(tokens.spacing.step5),
      primary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          if (draft.hasFailed) _ErrorLine(messages.eventsFromPostFailed),
          DesignSystemButton(
            key: const ValueKey('postEventSave'),
            label: number > 0
                ? messages.eventsFromPostSaving(number, count)
                : messages.eventsFromPostSave(count),
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            isLoading: draft.isSaving,
            onPressed: draft.isSaving
                ? null
                : () => _save(context, ref, suggested),
          ),
        ],
      ),
    );
  }
}
