import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/image_import.dart';

/// A clipboard image in a format the import accepts, with the file extension
/// the import stores it under.
typedef ClipboardImage = ({Uint8List data, String extension});

/// The format [bytes] are in, read from their leading magic bytes: `png`,
/// `jpg`, `bmp` (what Windows hands over), or `heic`/`heif` where the
/// platform can convert them. Null for anything the import does not accept.
@visibleForTesting
String? clipboardImageFormatOf(Uint8List bytes) {
  bool startsWith(List<int> magic) =>
      bytes.length >= magic.length &&
      Iterable<int>.generate(magic.length).every((i) => bytes[i] == magic[i]);

  if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (startsWith(const [0xFF, 0xD8, 0xFF])) return 'jpg';
  if (startsWith(const [0x42, 0x4D])) return 'bmp';
  if (!ImageImportConstants.supportsHighEfficiencyImageConversion()) {
    return null;
  }
  // ISO base media file: `ftyp` at offset 4, then the major brand.
  if (bytes.length < 12 || String.fromCharCodes(bytes, 4, 8) != 'ftyp') {
    return null;
  }
  final brand = String.fromCharCodes(bytes, 8, 12);
  if (const {'heic', 'heix', 'hevc', 'hevx', 'heim', 'heis'}.contains(brand)) {
    return 'heic';
  }
  if (const {'mif1', 'msf1'}.contains(brand)) return 'heif';
  return null;
}

/// The clipboard's image ready for import, or null when it holds none the
/// import accepts. A Windows BMP is re-encoded as PNG, off the UI isolate.
Future<ClipboardImage?> readClipboardImage(ClipboardImageReader read) async {
  final bytes = await read();
  if (bytes == null) return null;
  return switch (clipboardImageFormatOf(bytes)) {
    null => null,
    'bmp' => switch (await compute(_bmpToPng, bytes)) {
      final png? => (data: png, extension: 'png'),
      null => null,
    },
    final extension => (data: bytes, extension: extension),
  };
}

Uint8List? _bmpToPng(Uint8List bmp) {
  final image = img.decodeBmp(bmp);
  return image == null ? null : img.encodePng(image);
}

/// Imports the clipboard's image as a journal image linked to [linkedId] and
/// returns it, or null when the clipboard holds no image or the import
/// refused it.
///
/// Every paste goes through here, and only once the user tapped it: nothing
/// reads the clipboard to decide whether to offer a paste.
///
/// [analysisTrigger] runs for the created entry. [linkCollapsed] keeps the picture out of the host's timeline as an
/// expanded card; a cover or banner is already on screen as itself.
Future<ImportedImage?> importClipboardImage(
  ClipboardImageReader read, {
  required String? linkedId,
  String? categoryId,
  ImageAnalysisTrigger? analysisTrigger,
  bool linkCollapsed = false,
}) async {
  final image = await readClipboardImage(read);
  if (image == null) return null;
  return importPastedImages(
    data: image.data,
    fileExtension: image.extension,
    linkedId: linkedId,
    categoryId: categoryId,
    analysisTrigger: analysisTrigger,
    linkCollapsed: linkCollapsed,
  );
}
