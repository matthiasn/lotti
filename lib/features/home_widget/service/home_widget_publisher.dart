import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:home_widget/home_widget.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';
import 'package:lotti/features/home_widget/service/companion_portrait.dart';

/// The App Group the app and its widget extension share.
const homeWidgetAppGroupId = 'group.com.matthiasn.lotti';

/// The WidgetKit kinds, matching `kind` in `ios/LottiWidgets`.
const homeWidgetKinds = ['LottiCapture', 'LottiTasks', 'LottiHabits'];

/// The key the snapshot is stored under, read by the widget extension.
const homeWidgetSnapshotKey = 'snapshot';

/// The key one of the companion's portraits is filed under; absent when she
/// is off.
String homeWidgetPortraitKey(CompanionPortrait portrait) =>
    'companion_${portrait.name}';

/// The part of the `home_widget` plugin the app uses, so tests can stand in.
abstract class HomeWidgetBridge {
  Future<void> setAppGroupId(String id);
  Future<void> saveData(String key, String value);

  /// Stores [png] in the shared container and its path under [key].
  Future<void> saveImage(String key, Uint8List png);

  /// Removes what [key] holds, its file included.
  Future<void> clear(String key);
  Future<void> reload(String kind);
  Future<Uri?> initialLaunchUri();
  Stream<Uri?> get clicks;
}

class PluginHomeWidgetBridge implements HomeWidgetBridge {
  const new();

  @override
  Future<void> setAppGroupId(String id) => HomeWidget.setAppGroupId(id);

  @override
  Future<void> saveData(String key, String value) =>
      HomeWidget.saveWidgetData<String>(key, value);

  @override
  Future<void> saveImage(String key, Uint8List png) =>
      HomeWidget.saveFile(key, png, extension: 'png');

  @override
  Future<void> clear(String key) =>
      HomeWidget.saveWidgetData<String>(key, null);

  @override
  Future<void> reload(String kind) => HomeWidget.updateWidget(iOSName: kind);

  @override
  Future<Uri?> initialLaunchUri() =>
      HomeWidget.initiallyLaunchedFromHomeWidget();

  @override
  Stream<Uri?> get clicks => HomeWidget.widgetClicked;
}

/// Keeps the widgets' shared snapshot current.
///
/// Requests arriving within [debounce] of each other become one build, and an
/// unchanged snapshot is not written again: WidgetKit budgets reloads. A
/// refresh that fails withdraws the snapshot rather than leave an old one.
class HomeWidgetPublisher {
  new({
    required this.bridge,
    required this.build,
    required this.onError,
    this.debounce = const Duration(seconds: 2),
  });

  final HomeWidgetBridge bridge;
  final Future<HomeWidgetSnapshot> Function() build;
  final void Function(Object error, StackTrace stackTrace) onError;
  final Duration debounce;

  Timer? _timer;
  String? _written;
  bool _disposed = false;

  /// One queue of work per bridge, shared by every publisher writing through
  /// it: a publisher that retires clears the snapshot before its successor's
  /// first write, however long its own pending work takes.
  static final _queues = Expando<Future<void>>();

  Future<void> get _last => _queues[bridge] ?? Future<void>.value();

  set _last(Future<void> work) => _queues[bridge] = work;

  /// Asks for a fresh snapshot once changes settle.
  void schedule() {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(debounce, publish); // publish reports its own errors.
  }

  /// Builds and writes now. Publishes run one after another, across
  /// publishers too, so an older build never overwrites a newer one.
  Future<void> publish() => _last = _last.then((_) => _publish());

  /// Hands the widgets the companion's portraits as [render] draws them, or
  /// takes them away when [render] is null: she is switched off.
  Future<void> publishPortraits(
    Future<Uint8List> Function(CompanionPortrait portrait)? render,
  ) => _last = _last.then((_) async {
    if (_disposed) return;
    try {
      await bridge.setAppGroupId(homeWidgetAppGroupId);
      for (final portrait in CompanionPortrait.values) {
        // Disposed since the last step: the storage is no longer this
        // publisher's to write.
        if (_disposed) return;
        final key = homeWidgetPortraitKey(portrait);
        if (render == null) {
          await bridge.clear(key);
        } else {
          final png = await render(portrait);
          if (_disposed) return;
          await bridge.saveImage(key, png);
        }
      }
      if (_disposed) return;
      await _reload();
    } catch (error, stackTrace) {
      onError(error, stackTrace);
    }
  });

  /// Asks every widget to draw again. A publisher disposed meanwhile stops
  /// between widgets, unless it is [retiring] and the reload is its last act.
  /// One widget that cannot be reloaded does not keep the others from it;
  /// the first such failure is thrown once all were asked.
  Future<void> _reload({bool retiring = false}) async {
    (Object, StackTrace)? failure;
    for (final kind in homeWidgetKinds) {
      if (_disposed && !retiring) return;
      try {
        await bridge.reload(kind);
      } catch (error, stackTrace) {
        failure ??= (error, stackTrace);
      }
    }
    if (failure case (final error, final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> _publish() async {
    if (_disposed) return;
    try {
      final json = jsonEncode((await build()).toJson());
      if (_disposed || json == _written) return;
      await bridge.setAppGroupId(homeWidgetAppGroupId);
      if (_disposed) return;
      await bridge.saveData(homeWidgetSnapshotKey, json);
      if (_disposed) return;
      await _reload();
      _written = json;
    } catch (error, stackTrace) {
      onError(error, stackTrace);
      // A disposed publisher's failure is no reason to take away what its
      // successor has written since.
      if (!_disposed) await _withdraw();
    }
  }

  /// Takes the snapshot away after a refresh that failed, so the widgets ask
  /// for the app instead of showing what may no longer be allowed: titles
  /// switched off since, or another profile's numbers.
  Future<void> _withdraw() async {
    _written = null;
    try {
      await bridge.clear(homeWidgetSnapshotKey);
      await _reload();
    } catch (error, stackTrace) {
      onError(error, stackTrace);
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }

  /// Stops, and takes the snapshot away: the host is leaving, as on a
  /// profile switch, and its numbers are not the next profile's to show.
  /// The portraits stay; they are not journal content, and the next host
  /// replaces them.
  Future<void> retire() {
    dispose();
    return _last = _last.then((_) async {
      try {
        await bridge.setAppGroupId(homeWidgetAppGroupId);
        await bridge.clear(homeWidgetSnapshotKey);
        await _reload(retiring: true);
      } catch (error, stackTrace) {
        onError(error, stackTrace);
      }
    });
  }
}
