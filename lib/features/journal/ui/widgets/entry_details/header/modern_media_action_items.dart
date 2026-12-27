import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/document_path_guard.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/media_file_actions.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

typedef MediaFileRevealCallback = Future<void> Function(String filePath);

class ModernSpeechItem extends ConsumerWidget {
  const new({
    required this.entryId,
    required this.pageIndexNotifier,
    super.key,
  });

  final String entryId;
  final ValueNotifier<int> pageIndexNotifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = entryControllerProvider(entryId);
    final entryState = ref.watch(provider).value;

    final item = entryState?.entry;
    if (item == null || item is! JournalAudio) {
      return const SizedBox.shrink();
    }

    return DsActionRow(
      icon: LottiIcons.transcribe,
      title: context.messages.speechModalTitle,
      trailing: DsActionRowTrailing.chevron,
      onTap: () => pageIndexNotifier.value = 1,
    );
  }
}

/// Reveals image and audio files in the platform file manager.
class ModernShowInFileManagerItem extends ConsumerWidget {
  const new({
    required this.entryId,
    this.fileActions = const MediaFileActions(),
    this.platform,
    this.onShowInFileManager,
    super.key,
  });

  final String entryId;
  final MediaFileActions fileActions;
  final MediaFilePlatform? platform;
  final MediaFileRevealCallback? onShowInFileManager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = entryControllerProvider(entryId);
    final entryState = ref.watch(provider).value;
    final entry = entryState?.entry;
    final resolvedPlatform = platform ?? MediaFileActions.currentPlatform();

    if (entryState == null ||
        entry == null ||
        !_hasMediaFile(entry) ||
        resolvedPlatform == MediaFilePlatform.unsupported) {
      return const SizedBox.shrink();
    }

    return DsActionRow(
      icon: LottiIcons.folderOpen,
      title: _showInFileManagerTitle(context, resolvedPlatform),
      onTap: () async {
        Navigator.of(context).pop();

        try {
          final filePath = await _mediaPathOf(entry);
          // The directory and file name arrive by sync: a path a peer pointed
          // outside the documents directory is refused, never revealed.
          if (!isInsideDocuments(getDocumentsDirectory().path, filePath)) {
            throw FileSystemException(
              'media path resolves outside the documents directory',
              filePath,
            );
          }
          final callback = onShowInFileManager;
          if (callback != null) {
            await callback(filePath);
          } else {
            await fileActions.revealInFileManager(
              filePath,
              platform: resolvedPlatform,
            );
          }
        } catch (error, stackTrace) {
          _captureMediaFileActionException(error, stackTrace);
        }
      },
    );
  }

  String _showInFileManagerTitle(
    BuildContext context,
    MediaFilePlatform platform,
  ) {
    final messages = context.messages;
    if (platform == MediaFilePlatform.macos) {
      return messages.mediaShowInFinderAction;
    }
    if (platform == MediaFilePlatform.windows) {
      return messages.mediaShowInFileExplorerAction;
    }
    return messages.mediaShowInFilesAction;
  }
}

bool _hasMediaFile(JournalEntity entry) =>
    entry is JournalImage || entry is JournalAudio || entry is JournalVideo;

Future<String> _mediaPathOf(JournalEntity entry) async => switch (entry) {
  final JournalImage image => getFullImagePath(image),
  final JournalVideo video => getFullVideoPath(video),
  _ => await AudioUtils.getFullAudioPath(entry as JournalAudio),
};

void _captureMediaFileActionException(
  Object error,
  StackTrace stackTrace,
) {
  if (getIt.isRegistered<DomainLogger>()) {
    getIt<DomainLogger>().error(
      LogDomain.persistence,
      error,
      stackTrace: stackTrace,
      subDomain: 'show_in_file_manager',
    );
  }
}

/// Modern styled share action item
class ModernShareItem extends ConsumerWidget {
  const new({
    required this.entryId,
    super.key,
  });

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = entryControllerProvider(entryId);
    final entryState = ref.watch(provider).value;
    final entry = entryState?.entry;

    if (entryState == null || entry == null || !_hasMediaFile(entry)) {
      return const SizedBox.shrink();
    }

    // Captured now: the tap runs after the sheet pops, maybe after this
    // widget is gone.
    final logger = ref.watch(domainLoggerProvider);

    // The directory and file name arrive by sync: a path a peer pointed
    // outside the documents directory is refused, never handed to the share
    // sheet, which would send that file out of the app.
    Future<void> share(String filePath) async {
      if (!isInsideDocuments(getDocumentsDirectory().path, filePath)) {
        logger.error(
          LogDomain.persistence,
          StateError(
            'shared media path resolves outside the documents '
            'directory',
          ),
          subDomain: 'ModernShareItem',
        );
        return;
      }
      await SharePlus.instance.share(ShareParams(files: [XFile(filePath)]));
    }

    return DsActionRow(
      icon: LottiIcons.share,
      title: context.messages.journalShareHint,
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        Navigator.of(context).pop();

        if (isLinux || isWindows) {
          return;
        }

        await share(await _mediaPathOf(entry));
      },
    );
  }
}
