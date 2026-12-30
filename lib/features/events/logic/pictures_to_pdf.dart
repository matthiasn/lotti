import 'dart:convert';
import 'dart:typed_data';

/// A PDF of A4 pages with one JPEG over the whole of each.
///
/// The pages are pictures because a PDF's own text would need every font on the
/// device, down to emoji and Chinese, inside of the file.
Uint8List picturesToPdf(
  List<Uint8List> jpegs, {
  required int width,
  required int height,
  required String title,
}) {
  final file = BytesBuilder(copy: false);
  final starts = <int>[];
  void write(String text) => file.add(ascii.encode(text));
  void object(String head, [List<int>? stream]) {
    starts.add(file.length);
    write('${starts.length} 0 obj\n');
    if (stream == null) {
      write('<<$head>>\n');
    } else {
      write('<<$head/Length ${stream.length}>>\nstream\n');
      file.add(stream);
      write('\nendstream\n');
    }
    write('endobj\n');
  }

  // Bytes over 127, by which programs know that it is no text file.
  write('%PDF-1.4\n');
  file.add(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  object('/Type/Catalog/Pages 2 0 R');
  final kids = [
    for (var page = 0; page < jpegs.length; page++) '${4 + 3 * page} 0 R',
  ];
  object('/Type/Pages/Count ${jpegs.length}/Kids[${kids.join(' ')}]');
  object('/Title<${_hex(title)}>/Producer(Lotti)');
  for (final jpeg in jpegs) {
    final page = starts.length + 1;
    object(
      '/Type/Page/Parent 2 0 R/MediaBox[0 0 595.28 841.89]'
      ' /Contents ${page + 1} 0 R'
      ' /Resources<</XObject<</P ${page + 2} 0 R>>>>',
    );
    object('', ascii.encode('595.28 0 0 841.89 0 0 cm /P Do'));
    object(
      '/Type/XObject/Subtype/Image/Width $width/Height $height'
      '/ColorSpace/DeviceRGB/BitsPerComponent 8/Filter/DCTDecode',
      jpeg,
    );
  }
  final table = file.length;
  write('xref\n0 ${starts.length + 1}\n0000000000 65535 f \n');
  for (final start in starts) {
    write('${'$start'.padLeft(10, '0')} 00000 n \n');
  }
  write(
    'trailer\n<</Size ${starts.length + 1}/Root 1 0 R/Info 3 0 R>>\n'
    'startxref\n$table\n%%EOF\n',
  );
  return file.takeBytes();
}

/// UTF-16 with its mark, which is how a PDF holds any letter there is.
String _hex(String text) => [
  0xFEFF,
  ...text.codeUnits,
].map((unit) => unit.toRadixString(16).padLeft(4, '0')).join();
