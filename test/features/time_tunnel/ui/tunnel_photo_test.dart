import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    String path, {
    Widget missing = const SizedBox.shrink(),
  }) => tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Center(
        child: SizedBox.square(
          dimension: 80,
          child: TunnelPhoto(path: path, missing: missing),
        ),
      ),
    ),
  );

  testWidgets('shows the photo filling its space, decoded small', (
    tester,
  ) async {
    final path = File('assets/icon/app_icon_1024.png').absolute.path;
    // Waits for this photo only: in a CI bundle another file may have left an
    // image in the shared cache that never loads.
    await tester.runAsync(() async {
      final loaded = Completer<void>();
      final stream = TunnelPhoto.providerFor(path)
          .resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener((image, _) {
        image.dispose();
        loaded.complete();
      }, onError: loaded.completeError);
      stream.addListener(listener);
      try {
        await loaded.future;
      } finally {
        stream.removeListener(listener);
      }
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

  testWidgets('a photo that cannot be read leaves its space to what the '
      'caller has', (tester) async {
    await tester.runAsync(() async {
      await pump(tester, '/nowhere/gone.jpg', missing: const Text('Sunrise'));
      await precacheImage(
        TunnelPhoto.providerFor('/nowhere/gone.jpg'),
        tester.element(find.byType(TunnelPhoto)),
        onError: (_, _) {},
      );
      await tester.pump();
    });
    expect(tester.takeException(), isNull);
    expect(find.byType(RawImage), findsNothing);
    expect(find.text('Sunrise'), findsOneWidget);
  });
}
