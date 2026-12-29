import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide isLinux, isWindows;
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/utils/platform.dart';

void main() {
  final from = DateTime.utc(2019, 9, 5);
  final to = DateTime.utc(2019, 10, 4);

  test('Android is asked when a photo was taken, and when it came onto the '
      'device only for one without that', () {
    expect(
      photosTakenBetween(from, to, platform: TargetPlatform.android),
      '(datetaken >= 1567641600000 AND datetaken < 1570147200000) OR '
      '((datetaken IS NULL OR datetaken = 0) AND '
      'date_added >= 1567641600 AND date_added < 1570147200)',
    );
  });

  test('Apple counts from the start of 2001', () {
    expect(
      photosTakenBetween(
        DateTime.utc(2001),
        DateTime.utc(2001, 1, 2),
        platform: TargetPlatform.iOS,
      ),
      'creationDate >= CAST(0.0, "NSDate") AND '
      'creationDate < CAST(86400.0, "NSDate")',
    );
  });

  test('there is none where photos are files', () {
    PhotoLibrary? library() {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return container.read(photoLibraryProvider);
    }

    final (wasLinux, wasWindows) = (isLinux, isWindows);
    addTearDown(() {
      isLinux = wasLinux;
      isWindows = wasWindows;
    });
    isWindows = false;
    isLinux = true;
    expect(library(), isNull);
    isLinux = false;
    expect(library(), isA<DevicePhotoLibrary>());
    isWindows = true;
    expect(library(), isNull);
  });
}
