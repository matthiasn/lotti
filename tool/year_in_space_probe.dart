/// Finds the step at which the year in space takes the app down on a device.
///
///     fvm flutter run --debug -d IPHONE -t tool/year_in_space_probe.dart
///
/// Climbs from the graphics context to the whole world over a tiny made-up
/// year, with no database and none of the app around it. Each step is written
/// to disk before it starts, so the next launch names the one that did not
/// come back, also after a native crash.
///
/// `--dart-define=UNLIT=true` leaves the lit material and the sky light out of
/// the `lit` step, and ends there.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' show ErrorCallback, PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_gpu/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_cards.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' show Vector3, Vector4;

const _unlit = bool.fromEnvironment('UNLIT');

void main() => runApp(
  YearInSpaceProbe(
    log: File('${Directory.systemTemp.path}/year_in_space_probe.log'),
  ),
);

/// The steps, in the order they run.
enum ProbeStep { context, resources, unlit, lit, year, done }

class YearInSpaceProbe extends StatefulWidget {
  const new({
    required this.log,
    this.hold = const Duration(seconds: 4),
    this.holdYear = const Duration(seconds: 60),
    this.steps = ProbeStep.values,
    super.key,
  });

  /// The breadcrumbs. What the last launch left is read and then replaced.
  final File log;

  /// How long a scene stays up before the next step.
  final Duration hold;
  final Duration holdYear;
  final List<ProbeStep> steps;

  @override
  State<YearInSpaceProbe> createState() => _YearInSpaceProbeState();
}

class _YearInSpaceProbeState extends State<YearInSpaceProbe>
    with TickerProviderStateMixin {
  late final TunnelMotionController _motion = TunnelMotionController(
    vsync: this,
  );
  String _before = 'no earlier run';
  String _now = '';
  Widget _world = const SizedBox.shrink();

  /// What a scene reported instead of throwing it to [_climb].
  Object? _failure;
  final FlutterExceptionHandler? _onFlutterError = FlutterError.onError;
  final ErrorCallback? _onPlatformError = PlatformDispatcher.instance.onError;

  @override
  void initState() {
    super.initState();
    FlutterError.onError = (details) {
      _fail(details.exception);
      FlutterError.dumpErrorToConsole(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _fail(error);
      return false;
    };
    if (widget.log.existsSync()) {
      final lines = widget.log.readAsLinesSync();
      _before = 'last run ended at: ${lines.lastOrNull ?? 'nothing written'}';
    }
    widget.log.writeAsStringSync('');
    _mark(_before, keep: false);
    unawaited(_climb());
  }

  @override
  void dispose() {
    FlutterError.onError = _onFlutterError;
    PlatformDispatcher.instance.onError = _onPlatformError;
    _motion.dispose();
    super.dispose();
  }

  void _mark(String line, {bool keep = true}) {
    debugPrint('YEAR_PROBE $line');
    if (!keep) return;
    _write(line);
    if (mounted) setState(() => _now = line);
  }

  void _write(String line) => widget.log.writeAsStringSync(
    '$line\n',
    mode: FileMode.append,
    flush: true,
  );

  /// Only to disk: this can come in the middle of a build. [_show] ends the
  /// step.
  void _fail(Object error) {
    if (_failure != null) return;
    _failure = error;
    _write('reported: $error');
  }

  Future<void> _climb() async {
    for (final step in widget.steps) {
      _mark('${step.name}: start');
      // Lets the line reach the screen before the step can block it.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      try {
        await _run(step);
      } on Object catch (error) {
        _mark('${step.name}: Dart error, no crash: $error');
        return;
      }
      if (!mounted) return;
      _mark('${step.name}: ok');
      if (_unlit && step == ProbeStep.lit) return;
    }
  }

  Future<void> _run(ProbeStep step) async {
    switch (step) {
      case ProbeStep.context:
        _mark('context: colour ${gpu.gpuContext.defaultColorFormat.name}');
      case ProbeStep.resources:
        await Scene.initializeStaticResources();
      case ProbeStep.unlit:
        await _show(
          step,
          _ball(Scene(), Mesh(SphereGeometry(), _plain)),
          widget.hold,
        );
      case ProbeStep.lit:
        // What the year asks of the renderer besides its own shaders.
        final scene = Scene()..toneMapping = ToneMappingMode.aces;
        scene.postProcess
          ..bloom.enabled = true
          ..vignette.enabled = true
          ..filmGrain.enabled = true
          ..colorGrading.enabled = true;
        if (!_unlit) {
          scene.skyEnvironment = SkyEnvironment(
            await loadFmatSky('assets/shaders/year_in_space/sky.fmat'),
          );
        }
        final ball = _unlit
            ? Mesh(SphereGeometry(), _plain)
            : Mesh(
                SphereGeometry(),
                PhysicallyBasedMaterial()
                  ..metallicFactor = 0.9
                  ..roughnessFactor = 0.16,
              );
        await _show(step, _ball(scene, ball), widget.hold);
      case ProbeStep.year:
        await _show(step, _year(), widget.holdYear);
      case ProbeStep.done:
        setState(() => _world = const SizedBox.shrink());
    }
  }

  static final UnlitMaterial _plain = UnlitMaterial()
    ..baseColorFactor = Vector4(0.2, 0.7, 1, 1);

  static Widget _ball(Scene scene, Mesh ball) {
    scene.add(Node(mesh: ball));
    final camera = PerspectiveCamera(
      position: Vector3(0, 0, 3),
      target: Vector3.zero(),
    );
    return SceneView(scene, warmUp: true, cameraBuilder: (_) => camera);
  }

  Widget _year() {
    final scene = TunnelScene(
      buildTunnelYear(probeSources()),
      freeMomentColor: TunnelSceneHues.seasons.first.body,
    );
    final weeks = scene.year.weeks;
    final memories = yearSpaceMemories(
      scene.moments,
      TunnelDepths(tunnelWeekDepths(weeks, _motion.mode)),
    );
    _motion.setWeeks(weeks, moments: memories);
    return YearSpaceView(
      scene: scene,
      memories: memories,
      motion: _motion,
      look: CompanionLook.grandma,
      whenLineFor: (placed) => 'day ${placed.moment.at.day}',
      monthNameFor: (month) => 'Month ${month.month}',
      onOpen: (_) {},
      failed: const Center(child: Text('the world did not load')),
    );
  }

  /// Keeps [world] up for [time], with a sign of life every second.
  Future<void> _show(ProbeStep step, Widget world, Duration time) async {
    setState(() => _world = KeyedSubtree(key: ValueKey(step), child: world));
    for (var second = 1; second <= time.inSeconds; second++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      if (_failure case final failure?) throw StateError('$failure');
      final memory = ProcessInfo.currentRss >> 20;
      _mark('${step.name}: alive after ${second}s, $memory MB');
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _world),
          SafeArea(child: Text('$_before\n$_now')),
        ],
      ),
    ),
  );
}

/// Six made-up memories: no photos, nobody's data.
TunnelSources probeSources() {
  final now = DateTime(2026, 12, 23);
  return TunnelSources(
    now: now,
    events: [
      for (var i = 0; i < 6; i++)
        TunnelEventSource(
          id: 'probe-$i',
          at: now.subtract(Duration(days: 5 + i * 12)),
          title: 'Memory $i',
          stars: 4,
        ),
    ],
  );
}
