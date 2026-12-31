import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/map/place_files.dart';

void main() {
  late Directory support;
  late List<Uri> asked;
  late Map<String, http.Response> server;

  final towns = utf8.encode('the towns');
  final borders = utf8.encode('the borders');

  PlaceFile wanted(String name, List<int> bytes) =>
      (name: name, sha256: '${sha256.convert(bytes)}');

  PlaceFiles files() => PlaceFiles(
    client: MockClient((request) async {
      asked.add(request.url);
      return server[request.url.pathSegments.last]!;
    }),
    supportDirectory: () async => support,
    towns: wanted('towns.gz', towns),
    borders: wanted('borders.gz', borders),
  );

  File stored(String name) => File('${support.path}/places/v1/$name');

  setUp(() {
    support = Directory.systemTemp.createTempSync('place_files');
    asked = [];
    server = {
      'towns.gz': http.Response.bytes(towns, 200),
      'borders.gz': http.Response.bytes(borders, 200),
    };
  });

  tearDown(() => support.deleteSync(recursive: true));

  test('the files are downloaded once and then read from the disk', () async {
    final first = await files().load();
    expect(first.towns, towns);
    expect(first.borders, borders);
    expect(
      asked.map((url) => '$url'),
      everyElement(contains('.r2.dev/map/places/v1/')),
    );
    expect(asked, hasLength(2));

    server.clear();
    final second = await files().load();
    expect(second.towns, towns);
    expect(second.borders, borders);
    expect(asked, hasLength(2));
  });

  test('who asks during a download waits for the same one', () async {
    final one = files();
    final both = await Future.wait([one.load(), one.load()]);
    expect(both.map((data) => data.towns), everyElement(towns));
    expect(asked, hasLength(2));
  });

  test('everybody in the app is given the same one to ask', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(placeFilesProvider), same(placeFiles));
  });

  test('after a failure it can be asked again', () async {
    final one = files();
    server['towns.gz'] = http.Response('', 503);
    await expectLater(one.load(), throwsA(isA<HttpException>()));
    server['towns.gz'] = http.Response.bytes(towns, 200);
    expect((await one.load()).towns, towns);
  });

  test('a file that got damaged on the disk is downloaded again', () async {
    await files().load();
    // As long as before.
    stored('towns.gz').writeAsBytesSync(Uint8List(towns.length));
    asked.clear();

    expect((await files().load()).towns, towns);
    expect(asked.single.pathSegments.last, 'towns.gz');
    expect(stored('towns.gz').readAsBytesSync(), towns);
  });

  test('a file that is not what was expected is not kept', () async {
    server['borders.gz'] = http.Response.bytes(utf8.encode('not borders'), 200);

    await expectLater(files().load(), throwsA(isA<HttpException>()));
    expect(stored('towns.gz').existsSync(), isTrue);
    expect(stored('borders.gz').existsSync(), isFalse);
  });

  test('an answer without the file is an error', () async {
    server['towns.gz'] = http.Response('', 404);

    await expectLater(
      files().load(),
      throwsA(
        isA<HttpException>().having((it) => it.message, 'message', 'HTTP 404'),
      ),
    );
    expect(stored('towns.gz').existsSync(), isFalse);
  });
}
