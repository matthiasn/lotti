import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/demo/media/demo_media_asset.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/media/generated/demo_earth_tour_digests.g.dart';

void main() {
  test('holds the photos of the tasks and of the Earth tour, each once', () {
    expect(earthTourMediaAssets, hasLength(99));
    expect(
      demoMediaCatalog,
      hasLength(demoMediaAssets.length + earthTourMediaAssets.length),
    );
    expect(
      {for (final asset in demoMediaCatalog) asset.id},
      hasLength(demoMediaCatalog.length),
    );
    expect(
      {for (final asset in demoMediaCatalog) asset.relativePath},
      hasLength(demoMediaCatalog.length),
    );
  });

  test('every published photo of the tour is in the catalog', () {
    expect(
      {for (final asset in earthTourMediaAssets) asset.fileName},
      demoEarthTourDigests.keys.toSet(),
    );
    for (final asset in earthTourMediaAssets) {
      expect(asset.objectKey, 'demo/earth-tour/v1/${asset.fileName}');
      expect(asset.imageDirectory, '/demo_media/earth_tour/v1/');
    }
  });
}
