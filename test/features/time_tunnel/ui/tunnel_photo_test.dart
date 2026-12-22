import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';

void main() {
  Future<void> pump(WidgetTester tester, String path) => tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Center(
        child: SizedBox.square(dimension: 80, child: TunnelPhoto(path: path)),
      ),
    ),
  );

  testWidgets('shows the photo filling its space, decoded small', (
    tester,
  ) async {
    final path = File('assets/icon/app_icon_1024.png').absolute.path;
    await tester.runAsync(() async {
      final loaded = TunnelPhoto.providerFor(path)
          .resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener((image, _) => image.dispose());
      loaded.addListener(listener);
      while (imageCache.pendingImageCount > 0) {
        await Future<void>(() {});
      }
      loaded.removeListener(listener);
    });
    await pump(tester, path);
    await tester.pump();

    final image = tester.widget<RawImage>(find.byType(RawImage));
    expect(image.image, isNotNull);
    expect(image.fit, BoxFit.cover);
    expect(tester.getSize(find.byType(RawImage)), const Size(80, 80));
    final provider = TunnelPhoto.providerFor(path) as ResizeImage;
    expect(provider.width, 1080);
    expect(provider.policy, ResizeImagePolicy.fit);
  });

  testWidgets('a photo that cannot be read leaves its space empty', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await pump(tester, '/nowhere/gone.jpg');
      while (find.byType(RawImage).evaluate().isNotEmpty) {
        await Future<void>(() {});
        await tester.pump();
      }
    });
    expect(tester.takeException(), isNull);
    expect(find.byType(RawImage), findsNothing);
  });
}
