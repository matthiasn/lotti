import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/widgets/media/media_drop_target.dart';

import '../../widget_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Records desktop_drop's channel calls; bookmarks always open.
  List<String> recordDropChannel() {
    const channel = MethodChannel('desktop_drop');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    return calls;
  }

  group('importDroppedFiles', () {
    test('hands over the dropped files and skips directories', () async {
      final calls = recordDropChannel();
      List<XFile>? received;

      await importDroppedFiles(
        [
          DropItemFile('/drops/a.png'),
          DropItemDirectory('/drops/dir', const []),
        ],
        (files) async => received = files,
      );

      expect(received!.map((f) => f.path), ['/drops/a.png']);
      expect(calls, isEmpty, reason: 'no bookmark, no sandbox call');
    });

    test('a drop of only directories imports nothing', () async {
      var called = false;
      await importDroppedFiles(
        [DropItemDirectory('/drops/dir', const [])],
        (_) async => called = true,
      );
      expect(called, isFalse);
    });

    test('holds macOS sandbox access for the import, then releases it even '
        'when the import fails', () async {
      final calls = recordDropChannel();
      final file = DropItemFile(
        '/Users/penguin/a.png',
        extraAppleBookmark: Uint8List.fromList([1, 2, 3]),
      );

      await expectLater(
        importDroppedFiles([file], (files) async {
          expect(calls, ['startAccessingSecurityScopedResource']);
          throw StateError('import failed');
        }),
        throwsA(isA<StateError>()),
      );

      expect(calls, [
        'startAccessingSecurityScopedResource',
        'stopAccessingSecurityScopedResource',
      ]);
    });
  });

  testWidgets('MediaDropTarget renders its child inside a DropTarget and '
      'hands a drop to onFiles', (tester) async {
    List<XFile>? received;
    await tester.pumpWidget(
      makeTestableWidget(
        MediaDropTarget(
          onFiles: (files) async => received = files,
          child: const Text('child'),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(DropTarget),
        matching: find.text('child'),
      ),
      findsOneWidget,
    );

    tester.widget<DropTarget>(find.byType(DropTarget)).onDragDone!(
      DropDoneDetails(
        files: [DropItemFile('/drops/a.png')],
        localPosition: Offset.zero,
        globalPosition: Offset.zero,
      ),
    );
    await tester.pump();

    expect(received!.map((f) => f.path), ['/drops/a.png']);
  });
}
