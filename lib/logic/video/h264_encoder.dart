import 'dart:typed_data';

import 'package:lotti/logic/video/bit_writer.dart';
import 'package:lotti/logic/video/h264_tables.dart';
import 'package:lotti/logic/video/yuv_picture.dart';

/// How far to the right of a place and below it its content was in the picture
/// before, in pixels. Both must be even.
typedef Motion = ({int x, int y});

const Motion noMotion = (x: 0, y: 0);

/// Encodes pictures as H.264, in plain Dart so that it is the same on every
/// system.
///
/// It is made for slides: pictures that stand, move or grow as a whole, or fade
/// into each other. A macroblock is taken from the picture before, moved by one
/// of the motions the caller knows of, and what is different is added.
/// There is no search for motion, so filmed scenes would come out large.
///
/// Constrained baseline profile, which everything that plays video can play.
class H264Encoder {
  new(this.width, this.height, {this.framesPerSecond = 30})
    : _last = YuvPicture(width, height),
      _made = YuvPicture(width, height) {
    final blocks = _made.columns * _made.rows;
    _lumaCounts = Uint8List(blocks * 16);
    _uCounts = Uint8List(blocks * 4);
    _vCounts = Uint8List(blocks * 4);
    _motionX = Int32List(blocks);
    _motionY = Int32List(blocks);
  }

  final int width;
  final int height;
  final int framesPerSecond;

  YuvPicture _last;
  YuvPicture _made;

  /// What a player shows for the picture encoded last, to the bit.
  YuvPicture get shown => _last;

  late final Uint8List _lumaCounts;
  late final Uint8List _uCounts;
  late final Uint8List _vCounts;

  late final Int32List _motionX;
  late final Int32List _motionY;

  int _frame = 0;
  BitWriter _bits = BitWriter();

  final Int32List _block = Int32List(16);
  final Int32List _lumaLevels = Int32List(256);
  final Int32List _dcLevels = Int32List(16);
  final Int32List _dcs = Int32List(16);
  final Int32List _chromaLevels = Int32List(128);
  final Int32List _chromaDcs = Int32List(8);
  final Uint8List _predictedY = Uint8List(256);
  final Uint8List _predictedU = Uint8List(64);
  final Uint8List _predictedV = Uint8List(64);
  final Uint8List _triedY = Uint8List(256);

  /// What a player has to know before the first picture.
  late final Uint8List sequence = _nal(0x67, _sequence());
  late final Uint8List pictures = _nal(0x68, _pictures());

  BitWriter _sequence() {
    final columns = _made.columns;
    final rows = _made.rows;
    final right = columns * 16 - width;
    final below = rows * 16 - height;
    final bits = BitWriter()
      ..write(66, 8)
      ..write(0xC0, 8)
      ..write(40, 8)
      ..writeUnsigned(0)
      ..writeUnsigned(4)
      ..writeUnsigned(2)
      ..writeUnsigned(1)
      ..write(0, 1)
      ..writeUnsigned(columns - 1)
      ..writeUnsigned(rows - 1)
      ..write(3, 2);
    if (right == 0 && below == 0) {
      bits.write(0, 1);
    } else {
      bits
        ..write(1, 1)
        ..writeUnsigned(0)
        ..writeUnsigned(right >> 1)
        ..writeUnsigned(0)
        ..writeUnsigned(below >> 1);
    }
    // The colours are those of HD video, and pictures never come out of order.
    return bits
      ..write(1, 1)
      ..write(0, 2)
      ..write(1, 1)
      ..write(5, 3)
      ..write(0, 1)
      ..write(1, 1)
      ..write(1, 8)
      ..write(1, 8)
      ..write(1, 8)
      ..write(0, 1)
      ..write(1, 1)
      ..write(1, 32)
      ..write(framesPerSecond * 2, 32)
      ..write(1, 1)
      ..write(0, 3)
      ..write(1, 1)
      ..write(1, 1)
      ..writeUnsigned(0)
      ..writeUnsigned(0)
      ..writeUnsigned(11)
      ..writeUnsigned(11)
      ..writeUnsigned(0)
      ..writeUnsigned(1);
  }

  BitWriter _pictures() => BitWriter()
    ..writeUnsigned(0)
    ..writeUnsigned(0)
    ..write(0, 2)
    ..writeUnsigned(0)
    ..writeUnsigned(0)
    ..writeUnsigned(0)
    ..write(0, 3)
    ..writeSigned(0)
    ..writeSigned(0)
    ..writeSigned(0)
    ..write(1, 1)
    ..write(0, 2);

  static Uint8List _nal(int head, BitWriter bits) =>
      (bits..finish()).takeNal(head);

  /// The [picture] on its own, from which a player can start. Two that follow
  /// each other must have a different [id].
  Uint8List encodeWhole(
    YuvPicture picture, {
    required int quantizer,
    int id = 0,
  }) {
    _frame = 0;
    _startSlice(isWhole: true, quantizer: quantizer, id: id);
    for (var row = 0; row < picture.rows; row++) {
      for (var column = 0; column < picture.columns; column++) {
        _intra(picture, column, row);
      }
    }
    return _finish(0x65);
  }

  /// The [picture] by what is different from the one before. [motionsAt] says
  /// which motions to try for the macroblock at a pixel.
  Uint8List encodeNext(
    YuvPicture picture, {
    required int quantizer,
    List<Motion> Function(int x, int y) motionsAt = _still,
  }) {
    _startSlice(isWhole: false, quantizer: quantizer, id: 0);
    var skipped = 0;
    for (var row = 0; row < picture.rows; row++) {
      for (var column = 0; column < picture.columns; column++) {
        skipped = _inter(
          picture,
          column,
          row,
          motionsAt(column * 16, row * 16),
          skipped,
        );
      }
    }
    if (skipped > 0) _bits.writeUnsigned(skipped);
    return _finish(0x41);
  }

  static List<Motion> _still(int x, int y) => const [noMotion];

  Uint8List _finish(int head) {
    final made = _made;
    _made = _last;
    _last = made;
    _frame = (_frame + 1) & 0xFF;
    return _nal(head, _bits);
  }

  void _startSlice({
    required bool isWhole,
    required int quantizer,
    required int id,
  }) {
    _useQuantizer(quantizer, isWhole: isWhole);
    _bits = BitWriter()
      ..writeUnsigned(0)
      ..writeUnsigned(isWhole ? 7 : 5)
      ..writeUnsigned(0)
      ..write(_frame, 8);
    if (isWhole) {
      _bits
        ..writeUnsigned(id)
        ..write(0, 2);
    } else {
      _bits.write(0, 3);
    }
    _bits
      ..writeSigned(quantizer - 26)
      ..writeUnsigned(1);
  }

  // The quantizer.

  int _shift = 0;
  int _round = 0;
  int _chromaShift = 0;
  int _chromaRound = 0;
  final Int32List _quant = Int32List(16);
  final Int32List _dequant = Int32List(16);
  final Int32List _chromaQuant = Int32List(16);
  final Int32List _chromaDequant = Int32List(16);

  void _useQuantizer(int quantizer, {required bool isWhole}) {
    final chroma = quantizer < 30
        ? quantizer
        : chromaQuantizers[quantizer - 30];
    _shift = 15 + quantizer ~/ 6;
    _chromaShift = 15 + chroma ~/ 6;
    _round = (1 << _shift) ~/ (isWhole ? 3 : 6);
    _chromaRound = (1 << _chromaShift) ~/ (isWhole ? 3 : 6);
    for (var i = 0; i < 16; i++) {
      final odd = (i & 1) + ((i >> 2) & 1);
      final kind = switch (odd) {
        0 => 0,
        2 => 1,
        _ => 2,
      };
      _quant[i] = quantFactors[quantizer % 6][kind];
      _dequant[i] = dequantFactors[quantizer % 6][kind] << (quantizer ~/ 6);
      _chromaQuant[i] = quantFactors[chroma % 6][kind];
      _chromaDequant[i] = dequantFactors[chroma % 6][kind] << (chroma ~/ 6);
    }
  }

  // Macroblocks.

  void _intra(YuvPicture picture, int column, int row) {
    final stride = picture.stride;
    final at = row * 16 * stride + column * 16;
    final mode = _predictLuma(picture, at, column > 0, row > 0);
    final chromaMode = _predictChroma(picture, column, row);

    final hasAc = _codeLuma(picture.y, at, stride, isWhole: true);
    final chroma = _codeChroma(picture, column, row);
    _bits
      ..writeUnsigned(1 + mode + 4 * chroma + (hasAc ? 12 : 0))
      ..writeUnsigned(chromaMode)
      ..writeSigned(0);
    _writeBlock(_dcLevels, 0, 16, _neighbours(_lumaCounts, column, row, 0, 4));
    _writeLuma(column, row, hasAc ? 15 : 0, first: 1);
    _writeChroma(column, row, chroma);
  }

  /// The number of blocks skipped, with this one.
  int _inter(
    YuvPicture picture,
    int column,
    int row,
    List<Motion> motions,
    int skipped,
  ) {
    final stride = picture.stride;
    final at = row * 16 * stride + column * 16;
    var motion = noMotion;
    var least = 1 << 30;
    for (final tried in motions) {
      _fetch(
        _last.y,
        stride,
        picture.rows * 16,
        column * 16 + tried.x,
        row * 16 + tried.y,
        16,
        _triedY,
      );
      final difference = _difference(picture.y, at, stride, least);
      if (difference < least) {
        least = difference;
        motion = tried;
        _predictedY.setAll(0, _triedY);
      }
    }
    final chromaStride = picture.chromaStride;
    final chromaRows = picture.rows * 8;
    final x = column * 8 + (motion.x >> 1);
    final y = row * 8 + (motion.y >> 1);
    _fetch(_last.u, chromaStride, chromaRows, x, y, 8, _predictedU);
    _fetch(_last.v, chromaStride, chromaRows, x, y, 8, _predictedV);

    final (:expected, :canSkip) = _expectedMotion(column, row);
    final place = row * picture.columns + column;
    _motionX[place] = motion.x;
    _motionY[place] = motion.y;

    final hasAny = _codeLuma(picture.y, at, stride, isWhole: false);
    final chroma = _codeChroma(picture, column, row);
    var pattern = chroma << 4;
    if (hasAny) {
      for (var part = 0; part < 4; part++) {
        if (_hasLevels(_lumaLevels, part * 64, 64)) pattern |= 1 << part;
      }
    }
    if (pattern == 0 && motion == (canSkip ? expected : noMotion)) {
      _clearCounts(column, row);
      return skipped + 1;
    }
    _bits
      ..writeUnsigned(skipped)
      ..writeUnsigned(0)
      ..writeSigned((motion.x - expected.x) * 4)
      ..writeSigned((motion.y - expected.y) * 4)
      ..writeUnsigned(interPatterns.indexOf(pattern));
    if (pattern != 0) _bits.writeSigned(0);
    _writeLuma(column, row, pattern & 15, first: 0);
    _writeChroma(column, row, chroma);
    return 0;
  }

  /// The motion that is expected here from what is around. A skipped block has
  /// that one if it can skip, and stands still if not.
  ({Motion expected, bool canSkip}) _expectedMotion(int column, int row) {
    final columns = _made.columns;
    final place = row * columns + column;
    Motion at(int place) => (x: _motionX[place], y: _motionY[place]);
    final left = column > 0 ? at(place - 1) : null;
    // With nothing above only the left one counts.
    if (row == 0) return (expected: left ?? noMotion, canSkip: false);
    final top = at(place - columns);
    final corner = column + 1 < columns
        ? at(place - columns + 1)
        : column > 0
        ? at(place - columns - 1)
        : null;
    if (corner == null && left == null) return (expected: top, canSkip: false);
    final a = left ?? noMotion;
    final c = corner ?? noMotion;
    return (
      expected: (x: _middle(a.x, top.x, c.x), y: _middle(a.y, top.y, c.y)),
      canSkip: left != null && left != noMotion && top != noMotion,
    );
  }

  static int _middle(int a, int b, int c) {
    final low = a < b ? a : b;
    final high = a < b ? b : a;
    return c < low ? low : (c > high ? high : c);
  }

  /// Copies a block out of a picture. Beyond its sides their pixels go on.
  static void _fetch(
    Uint8List from,
    int stride,
    int rows,
    int x,
    int y,
    int size,
    Uint8List to,
  ) {
    if (x >= 0 && x + size <= stride && y >= 0 && y + size <= rows) {
      for (var line = 0; line < size; line++) {
        final start = (y + line) * stride + x;
        to.setRange(line * size, (line + 1) * size, from, start);
      }
      return;
    }
    for (var line = 0; line < size; line++) {
      final start = (y + line).clamp(0, rows - 1) * stride;
      for (var i = 0; i < size; i++) {
        final place = x + i;
        to[line * size + i] =
            from[start +
                (place < 0 ? 0 : (place >= stride ? stride - 1 : place))];
      }
    }
  }

  int _difference(Uint8List source, int at, int stride, int enough) {
    final predicted = _triedY;
    var sum = 0;
    for (var line = 0; line < 16; line++) {
      final start = at + line * stride;
      final from = line * 16;
      for (var i = 0; i < 16; i++) {
        final difference = source[start + i] - predicted[from + i];
        sum += difference < 0 ? -difference : difference;
      }
      if (sum >= enough) return sum;
    }
    return sum;
  }

  static bool _hasLevels(Int32List levels, int from, int count) {
    for (var i = from; i < from + count; i++) {
      if (levels[i] != 0) return true;
    }
    return false;
  }

  void _clearCounts(int column, int row) {
    final place = (row * _made.columns + column) * 4;
    _lumaCounts.fillRange(place * 4, place * 4 + 16, 0);
    _uCounts.fillRange(place, place + 4, 0);
    _vCounts.fillRange(place, place + 4, 0);
  }

  // Prediction from the pixels around.

  /// Fills [_predictedY] the best way there is: 0 is from above, 1 from the
  /// left, and 2 their middle.
  int _predictLuma(YuvPicture picture, int at, bool hasLeft, bool hasTop) {
    final made = _made.y;
    final stride = picture.stride;
    var best = 2;
    var least = 1 << 30;
    for (var mode = 2; mode >= 0; mode--) {
      if (mode == 0 && !hasTop || mode == 1 && !hasLeft) continue;
      switch (mode) {
        case 0:
          for (var line = 0; line < 16; line++) {
            _triedY.setRange(line * 16, line * 16 + 16, made, at - stride);
          }
        case 1:
          for (var line = 0; line < 16; line++) {
            _triedY.fillRange(
              line * 16,
              line * 16 + 16,
              made[at + line * stride - 1],
            );
          }
        case _:
          var sum = 0;
          for (var i = 0; i < 16; i++) {
            if (hasTop) sum += made[at - stride + i];
            if (hasLeft) sum += made[at + i * stride - 1];
          }
          final middle = hasTop && hasLeft
              ? (sum + 16) >> 5
              : hasTop || hasLeft
              ? (sum + 8) >> 4
              : 128;
          _triedY.fillRange(0, 256, middle);
      }
      final difference = _difference(picture.y, at, stride, least);
      if (difference < least) {
        least = difference;
        best = mode;
        _predictedY.setAll(0, _triedY);
      }
    }
    return best;
  }

  /// Fills [_predictedU] and [_predictedV]: 0 is the middle, 1 from the left and
  /// 2 from above.
  int _predictChroma(YuvPicture picture, int column, int row) {
    final stride = picture.chromaStride;
    final at = row * 8 * stride + column * 8;
    final hasLeft = column > 0;
    final hasTop = row > 0;
    var best = 0;
    var least = 1 << 30;
    for (final mode in const [0, 1, 2, -1]) {
      // The best one again, unless it is what was tried last.
      final use = mode < 0 ? best : mode;
      if (use == 1 && !hasLeft || use == 2 && !hasTop) continue;
      _predictColour(_made.u, _predictedU, at, stride, use, hasLeft, hasTop);
      _predictColour(_made.v, _predictedV, at, stride, use, hasLeft, hasTop);
      if (mode < 0) break;
      var difference = 0;
      for (var line = 0; line < 8; line++) {
        final start = at + line * stride;
        for (var i = 0; i < 8; i++) {
          difference += (picture.u[start + i] - _predictedU[line * 8 + i])
              .abs();
          difference += (picture.v[start + i] - _predictedV[line * 8 + i])
              .abs();
        }
      }
      if (difference < least) {
        least = difference;
        best = mode;
      }
    }
    return best;
  }

  static void _predictColour(
    Uint8List made,
    Uint8List to,
    int at,
    int stride,
    int mode,
    bool hasLeft,
    bool hasTop,
  ) {
    for (var part = 0; part < 4; part++) {
      final x = (part & 1) * 4;
      final y = (part >> 1) * 4;
      var above = 0;
      var beside = 0;
      if (mode == 0) {
        for (var i = 0; i < 4; i++) {
          if (hasTop) above += made[at - stride + x + i];
          if (hasLeft) beside += made[at + (y + i) * stride - 1];
        }
      }
      // The corner ones rather go by the side they are at.
      final middle = !hasTop && !hasLeft
          ? 128
          : part == 1 && hasTop || !hasLeft
          ? (above + 2) >> 2
          : part == 2 || !hasTop
          ? (beside + 2) >> 2
          : (above + beside + 4) >> 3;
      for (var line = y; line < y + 4; line++) {
        for (var i = x; i < x + 4; i++) {
          to[line * 8 + i] = switch (mode) {
            0 => middle,
            1 => made[at + line * stride - 1],
            _ => made[at - stride + i],
          };
        }
      }
    }
  }

  // What is different from the prediction.

  /// Where each block of four by four begins, in the order they are written.
  static const _blockX = [0, 4, 0, 4, 8, 12, 8, 12, 0, 4, 0, 4, 8, 12, 8, 12];
  static const _blockY = [0, 0, 4, 4, 0, 0, 4, 4, 8, 8, 12, 12, 8, 8, 12, 12];

  /// Fills [_lumaLevels] from the difference to [_predictedY], and puts what a
  /// player will show into the picture made. A [isWhole] one has its first
  /// coefficients apart, in [_dcLevels]. Whether there are any levels.
  bool _codeLuma(
    Uint8List source,
    int at,
    int stride, {
    required bool isWhole,
  }) {
    final block = _block;
    final predicted = _predictedY;
    final made = _made.y;
    var hasAny = false;
    if (!isWhole) {
      // Nearly the same is the most frequent by far, and needs no more work.
      var isSame = true;
      for (var line = 0; line < 16 && isSame; line++) {
        final start = at + line * stride;
        for (var i = 0; i < 16; i++) {
          if (source[start + i] != predicted[line * 16 + i]) {
            isSame = false;
            break;
          }
        }
      }
      if (isSame) {
        _lumaLevels.fillRange(0, 256, 0);
        for (var line = 0; line < 16; line++) {
          made.setRange(
            at + line * stride,
            at + line * stride + 16,
            predicted,
            line * 16,
          );
        }
        return false;
      }
    }
    for (var index = 0; index < 16; index++) {
      final x = _blockX[index];
      final y = _blockY[index];
      for (var line = 0; line < 4; line++) {
        final start = at + (y + line) * stride + x;
        final from = (y + line) * 16 + x;
        for (var i = 0; i < 4; i++) {
          block[line * 4 + i] = source[start + i] - predicted[from + i];
        }
      }
      _transform(block);
      if (isWhole) _dcs[(y >> 2) * 4 + (x >> 2)] = block[0];
      for (var i = 0; i < 16; i++) {
        final place = zigzag[i];
        final level = isWhole && i == 0
            ? 0
            : _level(block[place], _quant[place], _round, _shift);
        if (level != 0) hasAny = true;
        _lumaLevels[index * 16 + i] = level;
      }
    }
    if (isWhole) _codeDcs();
    for (var index = 0; index < 16; index++) {
      final x = _blockX[index];
      final y = _blockY[index];
      for (var i = 0; i < 16; i++) {
        final place = zigzag[i];
        block[place] = _lumaLevels[index * 16 + i] * _dequant[place];
      }
      if (isWhole) block[0] = _dcs[(y >> 2) * 4 + (x >> 2)];
      _restore(
        block,
        predicted,
        y * 16 + x,
        16,
        made,
        at + y * stride + x,
        stride,
      );
    }
    return hasAny;
  }

  /// The sixteen first coefficients of a macroblock are transformed once more.
  void _codeDcs() {
    final dcs = _dcs;
    _hadamard(dcs);
    for (var i = 0; i < 16; i++) {
      _dcLevels[i] = _level(
        dcs[zigzag[i]] >> 1,
        _quant[0],
        _round * 2,
        _shift + 1,
      );
    }
    for (var i = 0; i < 16; i++) {
      dcs[zigzag[i]] = _dcLevels[i];
    }
    _hadamard(dcs);
    for (var i = 0; i < 16; i++) {
      dcs[i] = (dcs[i] * _dequant[0] + 2) >> 2;
    }
  }

  /// 0 when both colours are as predicted, 1 when only their middles are not,
  /// and 2 when there is more.
  int _codeChroma(YuvPicture picture, int column, int row) {
    final stride = picture.chromaStride;
    final at = row * 8 * stride + column * 8;
    final block = _block;
    var kind = 0;
    for (var colour = 0; colour < 2; colour++) {
      final source = colour == 0 ? picture.u : picture.v;
      final predicted = colour == 0 ? _predictedU : _predictedV;
      final made = colour == 0 ? _made.u : _made.v;
      for (var part = 0; part < 4; part++) {
        final x = (part & 1) * 4;
        final y = (part >> 1) * 4;
        for (var line = 0; line < 4; line++) {
          for (var i = 0; i < 4; i++) {
            block[line * 4 + i] =
                source[at + (y + line) * stride + x + i] -
                predicted[(y + line) * 8 + x + i];
          }
        }
        _transform(block);
        _chromaDcs[colour * 4 + part] = block[0];
        for (var i = 1; i < 16; i++) {
          final place = zigzag[i];
          final level = _level(
            block[place],
            _chromaQuant[place],
            _chromaRound,
            _chromaShift,
          );
          if (level != 0) kind = 2;
          _chromaLevels[(colour * 4 + part) * 16 + i] = level;
        }
      }
      _squares(_chromaDcs, colour * 4);
      for (var part = 0; part < 4; part++) {
        final level = _level(
          _chromaDcs[colour * 4 + part],
          _chromaQuant[0],
          _chromaRound * 2,
          _chromaShift + 1,
        );
        if (level != 0 && kind == 0) kind = 1;
        _chromaLevels[(colour * 4 + part) * 16] = level;
        _chromaDcs[colour * 4 + part] = level;
      }
      _squares(_chromaDcs, colour * 4);
      for (var part = 0; part < 4; part++) {
        final x = (part & 1) * 4;
        final y = (part >> 1) * 4;
        for (var i = 1; i < 16; i++) {
          final place = zigzag[i];
          block[place] =
              _chromaLevels[(colour * 4 + part) * 16 + i] *
              _chromaDequant[place];
        }
        block[0] = (_chromaDcs[colour * 4 + part] * _chromaDequant[0]) >> 1;
        _restore(
          block,
          predicted,
          y * 8 + x,
          8,
          made,
          at + y * stride + x,
          stride,
        );
      }
    }
    return kind;
  }

  static void _squares(Int32List four, int at) {
    final a = four[at];
    final b = four[at + 1];
    final c = four[at + 2];
    final d = four[at + 3];
    four[at] = a + b + c + d;
    four[at + 1] = a - b + c - d;
    four[at + 2] = a + b - c - d;
    four[at + 3] = a - b - c + d;
  }

  static int _level(int value, int factor, int round, int shift) => value < 0
      ? -((-value * factor + round) >> shift)
      : (value * factor + round) >> shift;

  static void _transform(Int32List block) {
    for (var i = 0; i < 16; i += 4) {
      final a = block[i] + block[i + 3];
      final b = block[i + 1] + block[i + 2];
      final c = block[i + 1] - block[i + 2];
      final d = block[i] - block[i + 3];
      block[i] = a + b;
      block[i + 1] = 2 * d + c;
      block[i + 2] = a - b;
      block[i + 3] = d - 2 * c;
    }
    for (var i = 0; i < 4; i++) {
      final a = block[i] + block[i + 12];
      final b = block[i + 4] + block[i + 8];
      final c = block[i + 4] - block[i + 8];
      final d = block[i] - block[i + 12];
      block[i] = a + b;
      block[i + 4] = 2 * d + c;
      block[i + 8] = a - b;
      block[i + 12] = d - 2 * c;
    }
  }

  static void _hadamard(Int32List block) {
    for (final (step, next) in const [(1, 4), (4, 1)]) {
      for (var i = 0; i < 4; i++) {
        final at = i * next;
        final a = block[at] + block[at + 3 * step];
        final b = block[at + step] + block[at + 2 * step];
        final c = block[at + step] - block[at + 2 * step];
        final d = block[at] - block[at + 3 * step];
        block[at] = a + b;
        block[at + step] = d + c;
        block[at + 2 * step] = a - b;
        block[at + 3 * step] = d - c;
      }
    }
  }

  /// Turns [block] back into pixels and adds them to what was predicted.
  static void _restore(
    Int32List block,
    Uint8List predicted,
    int from,
    int fromStride,
    Uint8List made,
    int at,
    int stride,
  ) {
    for (var i = 0; i < 16; i += 4) {
      final a = block[i] + block[i + 2];
      final b = block[i] - block[i + 2];
      final c = (block[i + 1] >> 1) - block[i + 3];
      final d = block[i + 1] + (block[i + 3] >> 1);
      block[i] = a + d;
      block[i + 1] = b + c;
      block[i + 2] = b - c;
      block[i + 3] = a - d;
    }
    for (var i = 0; i < 4; i++) {
      final a = block[i] + block[i + 8];
      final b = block[i] - block[i + 8];
      final c = (block[i + 4] >> 1) - block[i + 12];
      final d = block[i + 4] + (block[i + 12] >> 1);
      block[i] = a + d;
      block[i + 4] = b + c;
      block[i + 8] = b - c;
      block[i + 12] = a - d;
    }
    for (var line = 0; line < 4; line++) {
      for (var i = 0; i < 4; i++) {
        final value =
            predicted[from + line * fromStride + i] +
            ((block[line * 4 + i] + 32) >> 6);
        made[at + line * stride + i] = value < 0
            ? 0
            : (value > 255 ? 255 : value);
      }
    }
  }

  // Writing.

  /// How many coefficients the blocks to the left and above have, by which the
  /// code for this one's is chosen. [size] is how many blocks a macroblock has
  /// to a side.
  int _neighbours(Uint8List counts, int column, int row, int index, int size) {
    final columns = _made.columns;
    final each = size * size;
    final x = index % size;
    final y = index ~/ size;
    final place = (row * columns + column) * each;
    final hasLeft = x > 0 || column > 0;
    final hasTop = y > 0 || row > 0;
    final left = !hasLeft
        ? 0
        : x > 0
        ? counts[place + index - 1]
        : counts[place - each + index + size - 1];
    final top = !hasTop
        ? 0
        : y > 0
        ? counts[place + index - size]
        : counts[place - columns * each + index + each - size];
    return hasLeft && hasTop ? (left + top + 1) >> 1 : left + top;
  }

  /// Those of the four parts that are in [parts]. The coefficients begin at
  /// [first].
  void _writeLuma(int column, int row, int parts, {required int first}) {
    final place = (row * _made.columns + column) * 16;
    for (var index = 0; index < 16; index++) {
      final at = _blockY[index] + (_blockX[index] >> 2);
      if (parts & (1 << (index >> 2)) == 0) {
        _lumaCounts[place + at] = 0;
        continue;
      }
      _lumaCounts[place + at] = _writeBlock(
        _lumaLevels,
        index * 16 + first,
        16 - first,
        _neighbours(_lumaCounts, column, row, at, 4),
      );
    }
  }

  void _writeChroma(int column, int row, int kind) {
    final place = (row * _made.columns + column) * 4;
    if (kind > 0) {
      for (var colour = 0; colour < 2; colour++) {
        for (var part = 0; part < 4; part++) {
          _block[part] = _chromaLevels[(colour * 4 + part) * 16];
        }
        _writeBlock(_block, 0, 4, -1);
      }
    }
    for (var colour = 0; colour < 2; colour++) {
      final counts = colour == 0 ? _uCounts : _vCounts;
      for (var part = 0; part < 4; part++) {
        counts[place + part] = kind < 2
            ? 0
            : _writeBlock(
                _chromaLevels,
                (colour * 4 + part) * 16 + 1,
                15,
                _neighbours(counts, column, row, part, 2),
              );
      }
    }
  }

  /// Writes the coefficients of one block and says how many there are that are
  /// not zero. The [around] of -1 is for the middles of a colour.
  int _writeBlock(Int32List levels, int from, int count, int around) {
    final bits = _bits;
    var last = count - 1;
    while (last >= 0 && levels[from + last] == 0) {
      last--;
    }
    var total = 0;
    var ones = 0;
    var isOnes = true;
    for (var i = last; i >= 0; i--) {
      final level = levels[from + i];
      if (level == 0) continue;
      total++;
      if (isOnes && ones < 3 && (level == 1 || level == -1)) {
        ones++;
      } else {
        isOnes = false;
      }
    }
    final token = total * 4 + ones;
    if (around < 0) {
      bits.write(chromaDcTokenBits[token], chromaDcTokenLength[token]);
    } else if (around >= 8) {
      bits.write(total == 0 ? 3 : (total - 1) * 4 + ones, 6);
    } else {
      final table = around < 2 ? 0 : (around < 4 ? 1 : 2);
      bits.write(coeffTokenBits[table][token], coeffTokenLength[table][token]);
    }
    if (total == 0) return 0;

    var suffix = total > 10 && ones < 3 ? 1 : 0;
    var seen = 0;
    for (var i = last; i >= 0; i--) {
      final level = levels[from + i];
      if (level == 0) continue;
      if (seen < ones) {
        bits.write(level < 0 ? 1 : 0, 1);
        seen++;
        continue;
      }
      var code = level > 0 ? 2 * level - 2 : -2 * level - 1;
      if (seen == ones && ones < 3) code -= 2;
      seen++;
      if (suffix == 0 && code < 14) {
        bits.write(1, code + 1);
      } else if (suffix == 0 && code < 30) {
        bits
          ..write(1, 15)
          ..write(code - 14, 4);
      } else if (suffix > 0 && code < 15 << suffix) {
        bits
          ..write(1, (code >> suffix) + 1)
          ..write(code & ((1 << suffix) - 1), suffix);
      } else {
        bits
          ..write(1, 16)
          ..write(code - (suffix == 0 ? 30 : 15 << suffix), 12);
      }
      if (suffix == 0) suffix = 1;
      final size = level < 0 ? -level : level;
      if (size > 3 << (suffix - 1) && suffix < 6) suffix++;
    }

    var zeros = last + 1 - total;
    if (total < count) {
      if (around < 0) {
        bits.write(
          chromaDcZerosBits[total - 1][zeros],
          chromaDcZerosLength[total - 1][zeros],
        );
      } else {
        bits.write(
          totalZerosBits[total - 1][zeros],
          totalZerosLength[total - 1][zeros],
        );
      }
    }
    var run = 0;
    var left = total;
    for (var i = last; i >= 0 && zeros > 0 && left > 1; i--) {
      if (levels[from + i] == 0) continue;
      run = 0;
      while (levels[from + i - 1 - run] == 0) {
        run++;
      }
      final table = zeros > 6 ? 6 : zeros - 1;
      bits.write(runBeforeBits[table][run], runBeforeLength[table][run]);
      zeros -= run;
      left--;
    }
    return total;
  }
}
