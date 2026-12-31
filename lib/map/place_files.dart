import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

typedef PlaceData = ({Uint8List towns, Uint8List borders});

/// What a file has to be like, to be taken for whole.
typedef PlaceFile = ({String name, int bytes, String sha256});

/// The towns and the borders of the world, which name a place without a
/// network. Too large to come with the app, they are downloaded once and kept.
///
/// Every device gets the same files, so the server does not learn where
/// anybody was. `tool/cities/build_places.py` builds them. A version is never
/// changed or deleted: an older app may still ask for it.
class PlaceFiles {
  new({
    http.Client? client,
    Future<Directory> Function()? supportDirectory,
    @visibleForTesting this._towns = _townsV1,
    @visibleForTesting this._borders = _bordersV1,
  }) : _client = client ?? http.Client(),
       _supportDirectory = supportDirectory ?? getApplicationSupportDirectory;

  static const _version = 'v1';
  static const _source =
      'https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/map/places/$_version';
  static const PlaceFile _townsV1 = (
    name: 'cities.tsv.gz',
    bytes: 2155310,
    sha256: '930d232d766ab226716d881b38b05a02eb44a3ec1e94b2c0e94a6dc6536a4b84',
  );
  static const PlaceFile _bordersV1 = (
    name: 'borders.bin.gz',
    bytes: 3798126,
    sha256: '7cd46795ed544e5c00fecf256c360fb669ac531437a592343cb2d4d8def7f80e',
  );

  final http.Client _client;
  final Future<Directory> Function() _supportDirectory;
  final PlaceFile _towns;
  final PlaceFile _borders;

  /// The files from the disk, after a download where they are not there yet.
  /// Throws when that does not work, as without a network.
  /// Whoever asks meanwhile waits for the same download.
  Future<PlaceData> load() =>
      _loading ??= _loadAll().whenComplete(() => _loading = null);

  Future<PlaceData>? _loading;

  Future<PlaceData> _loadAll() async =>
      (towns: await _load(_towns), borders: await _load(_borders));

  Future<Uint8List> _load(PlaceFile wanted) async {
    final support = await _supportDirectory();
    final file = File('${support.path}/places/$_version/${wanted.name}');
    if (file.existsSync() && file.lengthSync() == wanted.bytes) {
      return file.readAsBytes();
    }
    final uri = Uri.parse('$_source/${wanted.name}');
    final response = await _client.get(uri).timeout(const Duration(minutes: 5));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    final bytes = response.bodyBytes;
    if (await compute(_digestOf, bytes) != wanted.sha256) {
      throw HttpException('Not the file that was expected', uri: uri);
    }
    // Under another name until it is whole.
    await file.parent.create(recursive: true);
    final part = File('${file.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
    return bytes;
  }
}

/// One for the whole app, so that nothing is downloaded twice at a time.
final placeFiles = PlaceFiles();

final placeFilesProvider = Provider<PlaceFiles>(
  (ref) => placeFiles,
  name: 'placeFilesProvider',
);

String _digestOf(Uint8List bytes) => sha256.convert(bytes).toString();
