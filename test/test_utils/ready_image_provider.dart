import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// An [ImageProvider] that hands out an already-decoded [image] at once, for
/// exercising how a widget lays out and paints a picture that has loaded.
///
/// The key and the frame both resolve synchronously, so no engine decode is
/// involved and the picture is there on the first pump inside `testWidgets`'
/// fake async zone (see test/README.md, "Image decoding never completes
/// inside `testWidgets`"). Make [image] in `setUpAll` with `createTestImage`;
/// each load hands out a clone, so the caller keeps and disposes its own.
class ReadyImageProvider extends ImageProvider<ReadyImageProvider> {
  const new(this.image);

  final ui.Image image;

  @override
  Future<ReadyImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ReadyImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    ReadyImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
  );
}
