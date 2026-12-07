import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:collection/collection.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// The A2UI surfaces of one conversation: one message processor of the
/// chat's [catalogs] for the whole thread, fed each reply's stored surface
/// and any surface the app composes itself.
///
/// [surfaces] are what to draw, by id: a reply's id, or an id of the app's
/// own. A reply new to the
/// thread is created, and one that left the thread is deleted. One whose
/// surface changed — an answer growing while it is written, a reply
/// re-read after sync — is updated in place (`updateDataModel`, then
/// `updateComponents`), so what it already shows stays mounted: a chart is
/// not rebuilt for every word that arrives under it. Only an update the
/// processor refuses falls back to delete and create. A surface the
/// processor refuses — a stored shape it cannot draw — is logged and left
/// out, so the reply falls back to its words.
///
/// A tapped quick reply comes back through the processor's actions as
/// [onQuickReply], with the reply's own words.
class AgentReplySurfaces extends StatefulWidget {
  const new({
    required this.catalogs,
    required this.surfaces,
    required this.logger,
    required this.onQuickReply,
    required this.child,
    super.key,
  });

  /// What the replies may be drawn from: the shared [agentReplyCatalog],
  /// or a chat's own catalog that builds on its components.
  final List<CatalogImplementation> catalogs;

  final Map<String, AgentReplySurface> surfaces;

  /// Receives a stored surface the processor refused.
  final DomainLogger logger;
  final ValueChanged<String> onQuickReply;
  final Widget child;

  /// The live surface reply [replyId] is drawn on, or null when it has none.
  static SurfaceModel<ComponentImplementation>? surfaceOf(
    BuildContext context,
    String replyId,
  ) => context
      .dependOnInheritedWidgetOfExactType<_AgentReplySurfacesScope>()
      ?.live[replyId];

  @override
  State<AgentReplySurfaces> createState() => _AgentReplySurfacesState();
}

class _AgentReplySurfacesState extends State<AgentReplySurfaces> {
  static const _equality = DeepCollectionEquality();

  late final _processor = MessageProcessor<ComponentImplementation>(
    catalogs: widget.catalogs,
  );

  /// What each reply's live surface was created from.
  final _fed = <String, AgentReplySurface>{};
  Map<String, SurfaceModel<ComponentImplementation>> _live = const {};

  @override
  void initState() {
    super.initState();
    _processor.model.onAction.subscribe((action) {
      final text = action.context['text'];
      if (action.name == agentQuickReplyAction &&
          text is String &&
          text.trim().isNotEmpty) {
        widget.onQuickReply(text.trim());
      }
    });
    _sync();
  }

  @override
  void didUpdateWidget(AgentReplySurfaces oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  /// Brings the processor's surfaces in line with [AgentReplySurfaces.surfaces].
  void _sync() {
    for (final id in _fed.keys.toList()) {
      final wanted = widget.surfaces[id];
      if (wanted != null &&
          (_equality.equals(wanted.message, _fed[id]!.message) ||
              _update(id, wanted))) {
        continue;
      }
      _process({
        'version': agentReplyProtocolVersion,
        'deleteSurface': {'surfaceId': _fed.remove(id)!.surfaceId},
      });
    }
    for (final MapEntry(key: id, value: surface) in widget.surfaces.entries) {
      if (_fed.containsKey(id) || surface.wordsOnly) continue;
      if (_process(surface.message)) _fed[id] = surface;
    }
    _live = {
      for (final MapEntry(key: id, value: surface) in _fed.entries)
        id: ?_processor.model.getSurface(surface.surfaceId),
    };
  }

  /// Brings reply [id]'s live surface to [wanted] without recreating it;
  /// false when it has to be recreated — it is words alone now, it is
  /// another surface, it was written under another protocol version or
  /// catalog (an update carries neither, so the live surface would keep the
  /// old ones), or the processor refused the update.
  bool _update(String id, AgentReplySurface wanted) {
    final fed = _fed[id]!;
    final create = wanted.message['createSurface'];
    final was = fed.message['createSurface'];
    if (wanted.wordsOnly ||
        wanted.surfaceId != fed.surfaceId ||
        create is! Map<String, Object?> ||
        was is! Map<String, Object?> ||
        wanted.message['version'] != fed.message['version'] ||
        create['catalogId'] != was['catalogId']) {
      return false;
    }
    // The data first, where it has any: the components bind to it.
    final updated =
        (create['dataModel'] == null ||
            _process({
              'version': agentReplyProtocolVersion,
              'updateDataModel': {
                'surfaceId': wanted.surfaceId,
                'path': '/',
                'value': create['dataModel'],
              },
            })) &&
        _process({
          'version': agentReplyProtocolVersion,
          'updateComponents': {
            'surfaceId': wanted.surfaceId,
            'components': create['components'],
          },
        });
    if (updated) _fed[id] = wanted;
    return updated;
  }

  /// Applies one A2UI message; false when the processor refuses it.
  bool _process(Map<String, Object?> message) {
    try {
      _processor.processMessages([message]);
      return true;
    } on A2uiError catch (error, stackTrace) {
      // The message is the agent's reply — model-written text — so only the
      // error's code is logged.
      widget.logger.error(
        LogDomain.agentWorkflow,
        error.code,
        stackTrace: stackTrace,
        subDomain: 'AgentReplySurfaces',
        message: 'A reply surface could not be drawn',
        errorType: error.runtimeType,
      );
      return false;
    }
  }

  @override
  void dispose() {
    _processor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _AgentReplySurfacesScope(live: _live, child: widget.child);
}

class _AgentReplySurfacesScope extends InheritedWidget {
  const new({required this.live, required super.child});

  final Map<String, SurfaceModel<ComponentImplementation>> live;

  @override
  bool updateShouldNotify(_AgentReplySurfacesScope oldWidget) =>
      !identical(live, oldWidget.live);
}
