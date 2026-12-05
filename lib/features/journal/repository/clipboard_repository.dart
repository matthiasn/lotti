import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pasteboard/pasteboard.dart';

/// Reads the image on the system clipboard, or null when there is none.
typedef ClipboardImageReader = Future<Uint8List?> Function();

/// The platform clipboard's image reader, wrapped in a provider so tests can
/// hand in their own bytes. Used by the image-paste flow to detect and read
/// pasteable images.
///
/// `pasteboard` hands over PNG on macOS, iOS and Linux, a BMP on Windows and
/// the copied file's own bytes on Android; `clipboard_images.dart` sorts that
/// out.
final Provider<ClipboardImageReader> clipboardImageReaderProvider =
    Provider.autoDispose<ClipboardImageReader>(
      (ref) =>
          () => Pasteboard.image,
      name: 'clipboardImageReaderProvider',
    );
