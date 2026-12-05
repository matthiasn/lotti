import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/journal/repository/app_clipboard_service.dart';
import 'package:riverpod/riverpod.dart';

import '../../../test_utils/clipboard_test_context.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('appClipboardProvider', () {
    late AppClipboard clipboard;

    setUp(() {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      clipboard = container.read(appClipboardProvider);
    });

    test('writes plain text through Flutter Clipboard', () async {
      final written = recordClipboardText();
      await clipboard.writePlainText('Hello');
      expect(written, ['Hello']);
    });

    test('keeps newlines as-is', () async {
      final written = recordClipboardText();
      await clipboard.writePlainText('line1\nline2');
      expect(written, ['line1\nline2']);
    });

    test('leaves the clipboard alone for an empty string', () async {
      final written = recordClipboardText();
      await clipboard.writePlainText('');
      expect(written, isEmpty);
    });
  });
}
