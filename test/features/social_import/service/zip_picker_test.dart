import 'dart:io';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FileSelector extends FileSelectorPlatform
    with MockPlatformInterfaceMixin {
  List<XFile> files = [];
  List<XTypeGroup>? types;

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    types = acceptedTypeGroups;
    return files;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.matthiasn.lotti/zip_picker');
  late File zip;
  late bool wasAndroid;

  setUp(() {
    zip = File(
      '${Directory.systemTemp.createTempSync('zip_picker').path}/export.zip',
    )..writeAsBytesSync([1, 2, 3]);
    wasAndroid = platform.isAndroid;
  });

  tearDown(() {
    platform.isAndroid = wasAndroid;
    zip.parent.deleteSync(recursive: true);
  });

  test("uses the platform's own dialog, for ZIPs only", () async {
    final before = FileSelectorPlatform.instance;
    final selector = _FileSelector()..files = [XFile(zip.path)];
    FileSelectorPlatform.instance = selector;
    addTearDown(() => FileSelectorPlatform.instance = before);
    platform.isAndroid = false;

    final picked = await const ZipPicker().pick();

    expect(picked, [(name: 'export.zip', path: zip.path, bytes: 3)]);
    expect(selector.types!.single.extensions, ['zip']);
    // There is no copy to delete.
    await const ZipPicker().forget(picked);
    expect(zip.existsSync(), isTrue);
  });

  test('on Android reads the copies its own picker makes', () async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'pick'
                ? [
                    {'name': 'facebook.zip', 'path': zip.path},
                  ]
                : null;
          });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    platform.isAndroid = true;

    final picked = await const ZipPicker().pick(
      keeping: [(name: 'one.zip', path: '/cache/one.zip', bytes: 1)],
    );
    await const ZipPicker().forget(picked);

    expect(picked, [(name: 'facebook.zip', path: zip.path, bytes: 3)]);
    expect(calls.map((it) => it.method), ['pick', 'forget']);
    expect(
      calls.map((it) => it.arguments),
      [
        ['/cache/one.zip'],
        [zip.path],
      ],
    );
  });
}
