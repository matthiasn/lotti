import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/utils/platform.dart';

/// A ZIP the user chose, readable at its path.
typedef PickedZip = ({String name, String path, int bytes});

/// Lets the user choose ZIPs of any size.
class ZipPicker {
  const new();

  /// Android has a picker of its own (`ZipPickerPlugin.kt`); the plugin's
  /// loads each file into memory, which an export of some hundred MB does not
  /// fit into. It copies them into the app's cache instead.
  static const _android = MethodChannel('com.matthiasn.lotti/zip_picker');

  /// Empty when the user chose none. Copies made for an earlier choice are
  /// deleted, except [keeping].
  Future<List<PickedZip>> pick({
    List<PickedZip> keeping = const [],
  }) async {
    if (isAndroid) {
      final files = await _android.invokeListMethod<Map<Object?, Object?>>(
        'pick',
        [for (final file in keeping) file.path],
      );
      return [
        for (final file in files ?? const <Map<Object?, Object?>>[])
          _zip(file['name']! as String, file['path']! as String),
      ];
    }
    final files = await openFiles(
      acceptedTypeGroups: const [
        XTypeGroup(
          extensions: ['zip'],
          mimeTypes: ['application/zip'],
          uniformTypeIdentifiers: ['public.zip-archive'],
        ),
      ],
    );
    return [for (final file in files) _zip(file.name, file.path)];
  }

  /// Deletes the copies made for [files], where picking them made any.
  Future<void> forget(List<PickedZip> files) async {
    if (!isAndroid) return;
    await _android.invokeMethod<void>('forget', [
      for (final file in files) file.path,
    ]);
  }

  static PickedZip _zip(String name, String path) =>
      (name: name, path: path, bytes: File(path).lengthSync());
}

final zipPickerProvider = Provider<ZipPicker>(
  (ref) => const ZipPicker(),
  name: 'zipPickerProvider',
);
