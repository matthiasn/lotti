import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter/widgets.dart';

/// Drop target for media files dragged in from the OS, built on
/// `desktop_drop` (macOS, Windows, Linux, Android; not iOS).
///
/// The platform hands over the dropped files' real on-disk paths, so a file
/// dragged from a file manager keeps its true `lastModified` timestamp (the
/// capture-time fallback for screenshots without EXIF data). A macOS file
/// promise (an image dragged out of a browser or Electron app) arrives as a
/// file the system wrote into the app's container, stamped with the drop
/// time. Directories are skipped.
class MediaDropTarget extends StatelessWidget {
  const new({
    required this.onFiles,
    required this.child,
    super.key,
  });

  final Future<void> Function(List<XFile> files) onFiles;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DropTarget(
      onDragDone: (details) => importDroppedFiles(details.files, onFiles),
      child: child,
    );
  }
}

/// Hands the files among [items] to [onFiles], holding the macOS sandbox's
/// access to each one that carries a security-scoped bookmark until
/// [onFiles] completes.
Future<void> importDroppedFiles(
  List<DropItem> items,
  Future<void> Function(List<XFile> files) onFiles,
) async {
  final files = items.whereType<DropItemFile>().toList(growable: false);
  if (files.isEmpty) return;
  final bookmarks = [
    for (final file in files)
      if (file.extraAppleBookmark case final bookmark? when bookmark.isNotEmpty)
        bookmark,
  ];
  for (final bookmark in bookmarks) {
    await DesktopDrop.instance.startAccessingSecurityScopedResource(
      bookmark: bookmark,
    );
  }
  try {
    await onFiles(files);
  } finally {
    for (final bookmark in bookmarks) {
      await DesktopDrop.instance.stopAccessingSecurityScopedResource(
        bookmark: bookmark,
      );
    }
  }
}
