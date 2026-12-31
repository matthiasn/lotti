import 'dart:typed_data';

/// A picture as video holds it: the brightness of each pixel, and the two
/// colours of each four. Its sides are filled up to whole macroblocks.
class YuvPicture {
  new(this.width, this.height)
    : columns = (width + 15) >> 4,
      rows = (height + 15) >> 4 {
    y = Uint8List(columns * rows * 256);
    u = Uint8List(columns * rows * 64);
    v = Uint8List(columns * rows * 64);
  }

  final int width;
  final int height;

  /// In macroblocks of 16 by 16 pixels.
  final int columns;
  final int rows;

  late final Uint8List y;
  late final Uint8List u;
  late final Uint8List v;

  int get stride => columns * 16;
  int get chromaStride => columns * 8;
}
