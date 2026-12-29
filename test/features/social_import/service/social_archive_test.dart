import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:path/path.dart' as p;

import '../social_export_fixtures.dart';

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('social_archive'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('several ZIPs read as one export', () {
    final archive = SocialArchive.open([
      writeZip(folder, '1.zip', {
        'posts/a.json': '{"text": "Grüße"}',
        'data/a.js': 'a = ["Grüße"]',
      }),
      writeZip(folder, '2.zip', {
        'media/b.jpg': [1, 2, 3],
      }),
    ]);
    addTearDown(archive.close);

    expect(archive.names, ['posts/a.json', 'data/a.js', 'media/b.jpg']);
    expect(archive.readJson('posts/a.json'), {'text': 'Grüße'});
    expect(archive.readText('data/a.js'), 'a = ["Grüße"]');
    expect(archive.sizeOf('media/b.jpg'), 3);
    expect(archive.sizeOf('media/gone.jpg'), isNull);
  });

  test('a file is unpacked where it is asked for, whatever its name says', () {
    final archive = SocialArchive.open([
      writeZip(folder, 'a.zip', {
        '../../escape.jpg': [1, 2, 3],
      }),
    ]);
    addTearDown(archive.close);
    final target = p.join(folder.path, 'photo.jpg');

    archive.extract('../../escape.jpg', target);

    expect(File(target).readAsBytesSync(), [1, 2, 3]);
    expect(
      folder.listSync().map((file) => p.basename(file.path)),
      unorderedEquals(['a.zip', 'photo.jpg']),
    );
  });

  test('a file that cannot be written leaves nothing half done', () {
    final archive = SocialArchive.open([
      writeZip(folder, 'a.zip', {
        'photo.jpg': [1, 2, 3],
      }),
    ]);
    addTearDown(archive.close);
    // A folder is in the way.
    final target = p.join(folder.path, 'taken');
    Directory(p.join(target, 'inside')).createSync(recursive: true);

    expect(
      () => archive.extract('photo.jpg', target),
      throwsA(isA<FileSystemException>()),
    );
    expect(File('$target.part').existsSync(), isFalse);
  });

  test('a ZIP that was cut off or is none is refused', () {
    final whole = File(
      writeZip(folder, 'a.zip', {'posts/a.json': '{}' * 200}),
    );
    final cut = File(p.join(folder.path, 'cut.zip'))
      ..writeAsBytesSync(whole.readAsBytesSync().sublist(0, 100));
    final page = File(p.join(folder.path, 'page.zip'))
      ..writeAsStringSync('<html></html>' * 20);

    for (final file in [cut, page]) {
      expect(
        () => SocialArchive.open([whole.path, file.path]),
        throwsA(isA<ArchiveException>()),
      );
    }
  });

  test('a file that changed since it was packed is refused', () {
    final zip = File(p.join(folder.path, 'a.zip'))
      ..writeAsBytesSync(
        ZipEncoder().encodeBytes(
          Archive()..addFile(
            ArchiveFile.string('posts/a.json', '{"timestamp": 100}')
              ..compression = CompressionType.none,
          ),
        ),
      );
    final bytes = latin1.decode(zip.readAsBytesSync());
    expect(bytes, contains('100}'));
    zip.writeAsBytesSync(latin1.encode(bytes.replaceFirst('100}', '900}')));

    final archive = SocialArchive.open([zip.path]);
    addTearDown(archive.close);
    expect(
      () => archive.readJson('posts/a.json'),
      throwsA(isA<ArchiveException>()),
    );
  });

  test('a file that is no JSON says so', () {
    final archive = SocialArchive.open([
      writeZip(folder, 'a.zip', {'posts/a.json': '{"text": '}),
    ]);
    addTearDown(archive.close);

    expect(() => archive.readJson('posts/a.json'), throwsFormatException);
  });
}
