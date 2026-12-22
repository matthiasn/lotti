import 'dart:async';
import 'dart:typed_data';

import 'package:lotti/features/home_widget/service/home_widget_publisher.dart';

/// Records what the app hands to the widgets and lets a test tap them.
class FakeHomeWidgetBridge implements HomeWidgetBridge {
  String? appGroupId;
  final saved = <String>[];

  /// What the App Group holds now, by key.
  final data = <String, String>{};
  final reloaded = <String>[];
  final images = <String, Uint8List>{};
  final cleared = <String>[];
  Exception? saveError;
  Exception? clearError;
  Exception? launchError;

  /// When set, the launch link is not answered before it completes.
  Completer<void>? launchGate;
  Uri? launchUri;
  final taps = StreamController<Uri?>.broadcast();

  /// When set, naming the App Group is not answered before it completes.
  Completer<void>? groupGate;

  /// The widget kind whose reload fails, if any.
  String? reloadFailing;

  /// When set, every reload waits for it after being recorded.
  Completer<void>? reloadGate;

  @override
  Future<void> setAppGroupId(String id) async {
    await groupGate?.future;
    appGroupId = id;
  }

  @override
  Future<void> saveData(String key, String value) async {
    if (saveError case final error?) throw error;
    saved.add(value);
    data[key] = value;
  }

  @override
  Future<void> saveImage(String key, Uint8List png) async => images[key] = png;

  @override
  Future<void> clear(String key) async {
    if (clearError case final error?) throw error;
    images.remove(key);
    data.remove(key);
    cleared.add(key);
  }

  @override
  Future<void> reload(String kind) async {
    reloaded.add(kind);
    if (kind == reloadFailing) throw StateError('reload $kind');
    await reloadGate?.future;
  }

  @override
  Future<Uri?> initialLaunchUri() async {
    if (launchError case final error?) throw error;
    await launchGate?.future;
    return launchUri;
  }

  @override
  Stream<Uri?> get clicks => taps.stream;
}
