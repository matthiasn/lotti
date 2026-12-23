import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter/painting.dart' show Color, Offset, Size;
import 'package:flutter_scene/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/year_space_camera.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_cards.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_companion.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_meshes.dart';
import 'package:vector_math/vector_math.dart'
    show Quaternion, Vector2, Vector3, Vector4;

/// World units for one unit of the tunnel's depth: a month is about 4.6 long.
const double _stretch = 1.41;

/// The middle of the rings, above the disc she stands on.
const double _middle = 1.25;

/// How many panes are drawn at once, and how far ahead and behind.
const int _paneCount = 26;
const double _ahead = 27;
const double _behind = 6;

const double _exposure = 0.92;
const double _saturation = 1.3;

const String _shaders = 'assets/shaders/year_in_space';

class _Ring {
  new(this.month, this.node, this.thin, this.ticks, this.light);

  final DateTime month;
  final Node node;
  final Node thin;
  final Node ticks;
  final UnlitMaterial light;
  double tau = 0;
}

class _Pane {
  new(this.placed, this.index, this.node);

  TunnelPlacedMoment placed;
  final int index;
  final Node node;
  FmatMaterial? material;
  bool ready = false;
  double shown = 0;

  /// How much it has come over to her, 0 to 1.
  double near = 0;
}

/// The year as a place in deep space: a ring for every month, the memories as
/// panes of glass between them, and the companion on a disc of light.
///
/// It draws the same [TunnelScene] and follows the same
/// [TunnelMotionController] as the canvas tunnel, so both show one year and
/// travel alike.
class YearSpaceWorld {
  new _({
    required this.motion,
    required this.whenLineFor,
    required this.monthNameFor,
    required CompanionLook look,
    required this._wires,
    required this._motes,
    required this._drawn,
    required this._fogs,
    required this._wash,
    required this._wake,
    required PreprocessedSky sky,
    required PreprocessedSky lights,
  }) : companion = YearSpaceCompanion(look: look) {
    _light(sky, lights);
    _build();
  }

  static Future<YearSpaceWorld> load({
    required TunnelMotionController motion,
    required String Function(TunnelPlacedMoment placed) whenLineFor,
    required String Function(DateTime month) monthNameFor,
    required CompanionLook look,
  }) async {
    await Scene.initializeStaticResources();
    Future<FmatMaterial> material(String name) =>
        loadFmatMaterial('$_shaders/$name.fmat');
    Future<PreprocessedSky> sky() => loadFmatSky('$_shaders/sky.fmat');
    final (wires, motes, drawn, wash, wake, fogs, back, lights) = await (
      material('wires'),
      material('motes'),
      material('companion'),
      material('glow'),
      material('glow'),
      Future.wait([for (var i = 0; i < _fogCount; i++) material('glow')]),
      sky(),
      sky(),
    ).wait;
    lights.parameters.setFloat('boxes', 1);
    return YearSpaceWorld._(
      motion: motion,
      whenLineFor: whenLineFor,
      monthNameFor: monthNameFor,
      look: look,
      wires: wires,
      motes: motes,
      drawn: drawn,
      fogs: fogs,
      wash: wash,
      wake: wake,
      sky: back,
      lights: lights,
    );
  }

  final TunnelMotionController motion;
  final String Function(TunnelPlacedMoment placed) whenLineFor;
  final String Function(DateTime month) monthNameFor;

  final Scene scene = Scene();
  final FmatMaterial _wires;
  final FmatMaterial _motes;
  final FmatMaterial _drawn;
  final List<FmatMaterial> _fogs;
  final FmatMaterial _wash;
  final FmatMaterial _wake;

  /// Her. Her drawing has to be in the widget tree.
  final YearSpaceCompanion companion;

  static const int _fogCount = 10;
  static const double _fogStep = 5.4;

  final Node _wireNode = Node();
  final Node _rider = Node();
  final Node _herNode = Node();
  final List<Node> _fogNodes = [];
  final List<_Ring> _rings = [];
  final Map<String, _Pane> _panes = {};
  final Map<Size, Geometry> _glass = {};
  List<TunnelPlacedMoment> _memories = const [];
  TunnelScene? _year;
  String? _greeted;

  double _time = 0;
  double _roundTime = 0;
  double _riding = 0;
  double _speed = 0;
  double _lastZ = 0;
  bool _disposed = false;
  bool _posed = false;

  /// Where the finger has turned the view to, in radians, and how much closer
  /// it stands.
  double _turn = 0;
  double _lift = 0;
  bool _held = false;

  late PerspectiveCamera camera = PerspectiveCamera();

  void _light(PreprocessedSky sky, PreprocessedSky lights) {
    scene
      ..skybox = Skybox(sky)
      ..skyEnvironment = SkyEnvironment(lights)
      ..environmentIntensity = 0.7
      ..exposure = _exposure
      ..toneMapping = ToneMappingMode.aces;
    scene.postProcess.bloom
      ..enabled = true
      ..threshold = 0.9
      ..intensity = 0.24
      ..scatter = 0.62;
    scene.postProcess.vignette
      ..enabled = true
      ..intensity = 0.34;
    scene.postProcess.filmGrain
      ..enabled = true
      ..intensity = 0.012;
    scene.postProcess.colorGrading
      ..enabled = true
      ..saturation = _saturation;
  }

  static UnlitMaterial _hot(Vector4 color) =>
      UnlitMaterial()..baseColorFactor = color;

  static final PhysicallyBasedMaterial _ringGlass = PhysicallyBasedMaterial()
    ..setBaseColor(TunnelSceneHues.space.toRgba())
    ..metallicFactor = 0.9
    ..roughnessFactor = 0.16;

  void _build() {
    _wireNode.addMesh(Mesh(spaceWires(), _wires));
    final motes = Node(mesh: Mesh(spaceMotes(), _motes))..frustumCulled = false;
    scene.addAll([_wireNode, motes, _rider]);

    final fog = spacePane(13, 10);
    for (final (i, material) in _fogs.indexed) {
      material.parameters
        ..setFloat('seed', i * 1.7)
        ..setVec4(
          'color',
          i % 3 == 0
              ? Vector4(0.366, 0.055, 0.012, 1)
              : Vector4(0.011, 0.114, 0.305, 1),
        );
      final node = Node(mesh: Mesh(fog, material));
      _fogNodes.add(node);
      scene.add(node);
    }
    _buildRider();
  }

  void _buildRider() {
    _wash.parameters
      ..setFloat('kind', 1)
      ..setVec4('color', Vector4(0.045, 0.42, 0.7, 1));
    _wake.parameters
      ..setFloat('kind', 2)
      ..setVec4('color', Vector4(0.22, 1.5, 2.2, 1));
    final flat = Quaternion.axisAngle(Vector3(1, 0, 0), -math.pi / 2);
    final disc = Node(
      mesh: Mesh(
        CylinderGeometry(
          topRadius: 0.46,
          bottomRadius: 0.38,
          height: 0.05,
          radialSegments: 72,
        ),
        PhysicallyBasedMaterial()
          ..setBaseColor(TunnelSceneHues.space.toRgba())
          ..metallicFactor = 0.6
          ..roughnessFactor = 0.3
          ..emissiveFactor = Vector4(0.001, 0.03, 0.045, 1),
      ),
    )..position = Vector3(0, -0.055, 0);
    final rim =
        Node(
            mesh: Mesh(
              spaceRing(0.46, 0.012, around: 96),
              _hot(Vector4(0.456, 3.09, 4, 1)),
            ),
          )
          ..rotation = flat
          ..position = Vector3(0, -0.05, 0);
    final wash = Node(mesh: Mesh(spacePane(2.2, 2.2), _wash))
      ..rotation = flat
      ..position = Vector3(0, -0.12, 0);
    final wake = Node(mesh: Mesh(spacePane(0.95, 7), _wake))
      ..rotation = Quaternion.axisAngle(Vector3(1, 0, 0), math.pi / 2)
      ..position = Vector3(0, -0.06, 3.5);
    _drawn.parameters
      ..setFloat('exposure', _exposure)
      ..setFloat('saturation', _saturation);
    _herNode
      ..addMesh(
        Mesh(
          spacePane(
            YearSpaceCompanion.width,
            YearSpaceCompanion.height,
            lift: YearSpaceCompanion.height / 2 - YearSpaceCompanion.foot,
          ),
          _drawn,
        ),
      )
      ..visible = false;
    Node lamp(Color color, double intensity, Vector3 at) => Node()
      ..position = at
      ..addComponent(
        PointLightComponent(
          PointLight(
            color: Vector3(color.r, color.g, color.b),
            intensity: intensity,
            range: 7,
          ),
        ),
      );
    _rider.addAll([
      disc,
      rim,
      wash,
      wake,
      _herNode,
      lamp(dsTokensDark.colors.text.highEmphasis, 9, Vector3(1.5, 2.7, 2.6)),
      lamp(TunnelSceneHues.seasons[2].body, 6, Vector3(-1.5, 1.4, -1.3)),
      lamp(TunnelSceneHues.seasons[1].crest, 5, Vector3(1.4, 0.2, -1)),
    ]);
  }

  /// The year to fly through. A newer one replaces it in place: what both
  /// hold stays up.
  void show(TunnelScene year, List<TunnelPlacedMoment> memories) {
    _year = year;
    final rings = {for (final ring in _rings) ring.month: ring};
    _rings.clear();
    for (final (:tau, :date) in year.monthStarts) {
      _rings.add((rings.remove(date) ?? _ring(date))..tau = tau);
    }
    rings.values.map((ring) => ring.node).forEach(scene.remove);

    _memories = memories;
    final byId = {for (final placed in _memories) placed.moment.id: placed};
    for (final pane in _panes.values.toList()) {
      final was = pane.placed;
      final now = byId[was.moment.id];
      if (now == null || yearSpaceCardSize(now) != yearSpaceCardSize(was)) {
        _drop(was.moment.id);
        continue;
      }
      pane.placed = now;
      if (yearSpaceSaysTheSame(was, now)) continue;
      _face(pane).catchError(_report);
    }
  }

  static final Geometry _ringBody = spaceRing(3.35, 0.075, along: 16);
  static final Geometry _ringLine = spaceRing(3.25, 0.016, around: 160);
  static final Geometry _ringThin = spaceRing(
    3.62,
    0.006,
    around: 160,
    along: 6,
    arc: math.pi * 1.35,
  );
  static final Geometry _ringTicks = spaceDayTicks();
  static final Geometry _nameplate = spacePane(1.7, 0.354);

  _Ring _ring(DateTime month) {
    final light = _hot(Vector4(1, 1, 1, 1));
    final thin = Node(mesh: Mesh(_ringThin, light));
    final ticks = Node(mesh: Mesh(_ringTicks, light));
    final node = Node()
      ..addMesh(Mesh(_ringBody, _ringGlass))
      ..addAll([Node(mesh: Mesh(_ringLine, light)), thin, ticks]);
    scene.add(node);
    _name(node, monthNameFor(month)).catchError(_report);
    return _Ring(month, node, thin, ticks, light);
  }

  Future<void> _name(Node ring, String name) async {
    final texture = await _texture(await yearSpaceMonthName(name));
    if (_disposed) return;
    final material = UnlitMaterial(colorTexture: texture)
      ..alphaMode = AlphaMode.blend;
    ring.add(
      Node(mesh: Mesh(_nameplate, material))..position = Vector3(0, 2.62, 0.05),
    );
  }

  /// A drag across the view turns it about her.
  void turnBy(Offset delta) {
    _held = true;
    _turn = (_turn - delta.dx * 0.006).clamp(-1.5, 1.5);
    _lift = (_lift + delta.dy * 0.004).clamp(-0.5, 0.9);
  }

  void release() => _held = false;

  void wave() => companion.play(GestureName.wave);

  double _zOf(double depth) => -depth * _stretch;

  /// Moves the world on by [dt] seconds for a view of [size] pixels.
  void step(double dt, Size size) {
    if (_year == null || size.isEmpty) return;
    // With reduced motion nothing here moves on its own.
    if (!motion.reduceMotion) _time += dt;
    // She stands a little on the near side of the date in focus, so what
    // happened then is beside her and not in her.
    final z = _zOf(motion.cameraZ) + 0.45;
    if (dt > 0) {
      final speed = (_lastZ - z) / dt;
      _speed += (speed - _speed) * math.min(1, dt * 4);
    }
    _lastZ = z;
    _moveCamera(dt, z, size);
    _moveScenery(z);
    _moveRings(z);
    _moveRider(dt, z);
    _movePanes(dt, z, size);
  }

  void _moveCamera(double dt, double z, Size size) {
    final flying = motion.isRiding && !motion.calm;
    if (flying) _roundTime += dt;
    if (!flying && _riding < 0.001) _roundTime = 0;
    _riding += ((flying ? 1 : 0) - _riding) * math.min(1, dt * 1.4);
    if (!_held) {
      final back = math.min<double>(1, dt * (_speed.abs() > 0.3 ? 1.2 : 0.15));
      _turn -= _turn * back;
      _lift -= _lift * back;
    }
    final view = yearSpaceBetween(
      yearSpaceRest,
      yearSpaceRound(_roundTime),
      _riding,
    );
    final sway = motion.calm ? 0.0 : 0.012;
    final (c, s) = (math.cos(_turn), math.sin(_turn));
    final position = Vector3(
      view.x * c + view.z * s + math.sin(_time * 1.7) * sway,
      view.y + _lift + math.sin(_time * 2.3 + 1) * sway,
      z - view.x * s + view.z * c,
    );
    final upright = size.height > size.width;
    final fov = upright ? math.min<double>(88, view.fov * 1.2) : view.fov;
    camera = PerspectiveCamera(
      fovRadiansY: fov * math.pi / 180,
      position: position,
      target: Vector3(
        view.lookX * c + view.lookZ * s,
        view.lookY,
        z - view.lookX * s + view.lookZ * c,
      ),
      up: Vector3(math.sin(view.roll), math.cos(view.roll), 0),
      fovNear: 0.05,
      fovFar: 400,
    );
  }

  void _moveScenery(double z) {
    _wireNode.position = Vector3(0, _middle, z - 25);
    _wires.parameters.setFloat('time', _time);
    _motes.parameters
      ..setFloat('time', _time)
      ..setFloat('center', z);
    // The fog stays where it is in the year; a plane that is left behind is
    // the next one ahead.
    const span = _fogCount * _fogStep;
    for (final (i, node) in _fogNodes.indexed) {
      final home = -i * _fogStep;
      final turns = ((home - (z + 6)) / span).ceil();
      node.position = Vector3(0, _middle, home - turns * span);
      _fogs[i].parameters.setFloat('time', _time);
    }
  }

  void _moveRings(double z) {
    for (final ring in _rings) {
      final at = _zOf(motion.depths.zOf(ring.tau));
      final d = at - z;
      ring.node
        ..visible = d > -48 && d < 8
        ..position = Vector3(0, _middle, at);
      final near = math.exp(-d * d * 0.22);
      final gain = 0.62 + near * 1.5;
      ring.light.baseColorFactor = Vector4(
        (0.098 + (1 - 0.098) * near) * gain,
        (0.716 + (0.254 - 0.716) * near) * gain,
        (1 + (0.045 - 1) * near) * gain,
        1,
      );
      ring.node.scale = Vector3.all(1 + near * 0.045);
      final spin = Vector3(0, 0, 1);
      ring.ticks.rotation = Quaternion.axisAngle(spin, _time * 0.12 + ring.tau);
      ring.thin.rotation = Quaternion.axisAngle(spin, ring.tau - _time * 0.35);
    }
  }

  void _moveRider(double dt, double z) {
    final sway = math.sin(_time * 1.25);
    final at = Vector3(sway * 0.05, math.sin(_time * 1.9) * 0.03, z);
    _rider
      ..position = at
      ..rotation = Quaternion.axisAngle(Vector3(0, 0, 1), -sway * 0.05);
    final to = camera.position - at;
    _herNode.rotation = Quaternion.axisAngle(
      Vector3(0, 1, 0),
      math.atan2(to.x, to.z),
    );
    // The first step gives her a pose to stand in.
    if (!motion.reduceMotion || !_posed) {
      companion.step(dt, lookAt: _glance());
      _posed = true;
    }
    if (companion.drawing.texture case final texture?) {
      _drawn.parameters.setTexture(
        'art',
        texture,
        sampler: gpu.SamplerOptions(
          minFilter: gpu.MinMagFilter.linear,
          magFilter: gpu.MinMagFilter.linear,
        ),
      );
      _herNode.visible = true;
    }
    _wash.parameters.setFloat('time', _time);
    _wake.parameters.setFloat('time', _time);
  }

  /// She looks at the memory that has come over to her.
  Offset? _glance() {
    for (final pane in _panes.values) {
      if (pane.near > 0.5) {
        final side = pane.node.position.x > 0 ? 1.0 : -1.0;
        return Offset(side * 0.8, -0.15);
      }
    }
    return null;
  }

  void _movePanes(double dt, double z, Size size) {
    for (final placed in _memories) {
      final at = _zOf(placed.depthIn(motion.depths));
      final d = at - z;
      final wanted = d > -_ahead && d < _behind;
      if (!wanted) {
        _drop(placed.moment.id);
        continue;
      }
      if (!_panes.containsKey(placed.moment.id) && _panes.length < _paneCount) {
        _add(placed).catchError(_report);
      }
    }
    // Only what is passed slowly comes over: nothing darts about.
    final close = yearSpaceAtHand(
      _memories,
      motion.depths,
      motion.cameraZ,
      among: motion.focus?.ids,
    );
    final focus = _speed.abs() < 2.6 ? close?.moment.id : null;
    final pace = motion.reduceMotion ? double.infinity : 2.2;
    final upright = size.height > size.width;
    for (final pane in _panes.values) {
      final mine = pane.placed.moment.id == focus;
      pane
        ..near +=
            ((mine ? 1 : 0) - pane.near) *
            (dt > 0 ? math.min<double>(1, dt * pace) : 0)
        ..shown += ((pane.ready ? 1 : 0) - pane.shown) * math.min(1, dt * 2.5);
      final a = pane.index * 2.4 + 0.5;
      final d = 2.15 + (pane.index % 3) * 0.28;
      final (hx, hy) = (math.cos(a) * d, _middle + math.sin(a) * d * 0.86);
      final side = hx > 0 ? 1.0 : -1.0;
      final near = pane.near * pane.near * (3 - 2 * pane.near);
      double ease(double from, double to) => from + (to - from) * near;
      final x = ease(hx, side * (upright ? 0.42 : 1.15));
      final y =
          ease(hy, upright ? 2.2 : 1.55) + math.sin(_time + pane.index) * 0.03;
      final at = Vector3(x, y, _zOf(pane.placed.depthIn(motion.depths)));
      final to = camera.position - at;
      final face = math.atan2(to.x, to.z);
      pane.node
        ..visible = pane.shown > 0.01
        ..position = at
        ..rotation =
            Quaternion.axisAngle(
              Vector3(0, 1, 0),
              ease(-math.cos(a) * 0.75, face * 0.8),
            ) *
            Quaternion.axisAngle(
              Vector3(1, 0, 0),
              ease(math.sin(a) * 0.35, 0),
            );
      pane.material?.parameters
        ?..setFloat('time', _time)
        ..setFloat('lit', near * 0.8)
        ..setFloat('alpha', pane.shown);
      if (mine && pane.near > 0.35 && _greeted != focus) {
        _greeted = focus;
        companion.play(
          side > 0 ? GestureName.presentRight : GestureName.presentLeft,
        );
      }
    }
  }

  /// Puts up the pane of [placed]. Once per memory: it stays in [_panes]
  /// while it loads, and a pane that fails stays invisible.
  Future<void> _add(TunnelPlacedMoment placed) async {
    final node = Node()..visible = false;
    final pane = _Pane(placed, _memories.indexOf(placed), node);
    _panes[placed.moment.id] = pane;
    scene.add(node);
    final size = yearSpaceCardSize(placed);
    final material = await loadFmatMaterial('$_shaders/glass_card.fmat');
    if (!_isUp(pane)) return;
    material.parameters.setVec2('size', Vector2(size.width, size.height));
    node.addMesh(Mesh(_glass[size] ??= spaceGlass(size), material));
    pane.material = material;
    await _face(pane);
  }

  /// Nothing waits for a card or a label, so what goes wrong is told here.
  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );

  /// Paints what the pane's memory says now; until then it shows what it did.
  Future<void> _face(_Pane pane) async {
    final placed = pane.placed;
    final face = await _texture(
      await yearSpaceCardFace(placed, whenLineFor(placed)),
    );
    // A refresh paints again only what reads differently, so this one counts
    // unless it did.
    if (!_isUp(pane) || !yearSpaceSaysTheSame(pane.placed, placed)) return;
    pane.material?.parameters.setTextureSource('face', face);
    pane.ready = true;
  }

  static Future<Texture2D> _texture(ui.Image image) async {
    final texture = await Texture2D.fromImage(image);
    image.dispose();
    return texture;
  }

  bool _isUp(_Pane pane) => !_disposed && _panes[pane.placed.moment.id] == pane;

  void _drop(String id) {
    final pane = _panes.remove(id);
    if (pane != null) scene.remove(pane.node);
  }

  void dispose() {
    _disposed = true;
    companion.dispose();
  }

  /// What is under [point] in a view of [size]: a memory, her, or nothing.
  ({TunnelPlacedMoment? memory, bool her}) touched(Offset point, Size size) {
    final panes = {for (final pane in _panes.values) pane.node: pane.placed};
    final hit = scene.raycast(
      camera.screenPointToRay(
        Vector2(point.dx, point.dy),
        Size2D(size.width, size.height),
      ),
      where: (node) => node == _herNode || panes.containsKey(node),
    );
    return (memory: panes[hit?.node], her: hit?.node == _herNode);
  }
}
