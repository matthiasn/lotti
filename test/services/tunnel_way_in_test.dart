import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/tunnel_way_in.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('leads into the tunnel while it is on, not before that is '
      'known', (tester) async {
    final went = <String>[];
    beamToNamedOverride = went.add;
    addTearDown(() => beamToNamedOverride = null);
    final unknown = StreamController<bool>();
    addTearDown(unknown.close);
    for (final on in [
      Stream.value(true),
      Stream.value(false),
      unknown.stream,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: watchTunnelWayIn(ref, '/tunnel?event=feast'),
              child: const Text('show'),
            ),
          ),
          overrides: [
            configFlagProvider(
              enableTimeTunnelFlag,
            ).overrideWith((ref) => on),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.text('show'));
    }
    expect(went, ['/tunnel?event=feast']);
  });
}
