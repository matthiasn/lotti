import 'package:meta/meta.dart';

/// The A2UI protocol version an agent's reply surfaces are written in.
const agentReplyProtocolVersion = '1.0';

/// The id of the shared reply catalog: what any agent chat can draw.
const agentReplyCatalogId = 'https://lotti.app/catalogs/agent_reply.json';

/// The components every reply catalog carries, by the name an A2UI
/// component carries as its `component`.
abstract final class AgentReplyComponents {
  /// The reply itself: its components, in order (`children`). Never the
  /// model's to write: the app adds it as the surface's root.
  static const reply = 'Reply';

  /// The agent's words (`text`, Markdown).
  static const text = 'Text';

  /// Short replies the user can tap to answer (`options`).
  static const quickReplies = 'QuickReplies';

  /// The tasks the agent's turn made (`ids`), each drawn by the chat with
  /// what it can still change there — its category. Never the model's to
  /// write: the app lists what the turn's tools made.
  static const madeTasks = 'MadeTasks';

  /// The changes the agent's turn proposed (`ids`), each drawn by the chat
  /// with what decides it there — Accept and Reject. Never the model's to
  /// write: the app lists what the turn's tools proposed.
  static const proposals = 'Proposals';
}

/// One agent reply as stored: the A2UI v1.0 `createSurface` message that
/// draws it.
@immutable
class AgentReplySurface {
  const new(this.message);

  /// The surface of reply [surfaceId] in the shared catalog: the agent's
  /// [text], the changes its turn proposed ([proposalIds]), the tasks it
  /// made ([madeTaskIds]) and the replies it offers to tap ([quickReplies])
  /// — each left out when empty.
  factory compose({
    required String surfaceId,
    required String text,
    List<String> proposalIds = const [],
    List<String> madeTaskIds = const [],
    List<String> quickReplies = const [],
  }) {
    final components = <Map<String, Object?>>[
      {'component': AgentReplyComponents.text, 'text': text},
      if (proposalIds.isNotEmpty)
        {'component': AgentReplyComponents.proposals, 'ids': proposalIds},
      if (madeTaskIds.isNotEmpty)
        {'component': AgentReplyComponents.madeTasks, 'ids': madeTaskIds},
      if (quickReplies.isNotEmpty)
        {
          'component': AgentReplyComponents.quickReplies,
          'options': quickReplies,
        },
    ];
    final drawn = [
      for (final (index, component) in components.indexed)
        {...component, 'id': 'c$index'},
    ];
    return AgentReplySurface({
      'version': agentReplyProtocolVersion,
      'createSurface': {
        'surfaceId': surfaceId,
        'catalogId': agentReplyCatalogId,
        'components': [
          {
            'id': 'root',
            'component': AgentReplyComponents.reply,
            'children': [for (final component in drawn) component['id']],
          },
          ...drawn,
        ],
      },
    });
  }

  /// The stored A2UI message, as a message processor takes it.
  final Map<String, Object?> message;

  /// Reads a surface a reply stored; null for a shape this build does not
  /// know.
  static AgentReplySurface? fromJson(Object? json) {
    if (!isSurfaceJson(json)) return null;
    return AgentReplySurface(json! as Map<String, Object?>);
  }

  /// Whether [json] has the shape of a stored surface.
  static bool isSurfaceJson(Object? json) {
    if (json is! Map<String, Object?>) return false;
    final create = json['createSurface'];
    return json['version'] is String &&
        create is Map &&
        create['surfaceId'] is String &&
        create['components'] is List;
  }

  Map<Object?, Object?> get _create => message['createSurface']! as Map;

  /// The reply this surface draws.
  String get surfaceId => _create['surfaceId']! as String;

  /// Its components but the root, in stored order.
  @protected
  Iterable<Map<Object?, Object?>> get components =>
      (_create['components']! as List).whereType<Map<Object?, Object?>>().where(
        (c) => c['component'] != AgentReplyComponents.reply,
      );

  /// The ids its [component]s list, in order: the tasks a turn made, the
  /// changes it proposed.
  List<String> idsOf(String component) => [
    for (final c in components)
      if (c['component'] == component && c['ids'] is List)
        ...(c['ids']! as List).whereType<String>(),
  ];

  /// Whether it offers replies to tap: a question of its own.
  bool get hasQuickReplies => components.any(
    (c) => c['component'] == AgentReplyComponents.quickReplies,
  );

  /// Whether it draws nothing but the agent's words: such a reply needs no
  /// surface.
  bool get wordsOnly =>
      components.every((c) => c['component'] == AgentReplyComponents.text);

  @override
  String toString() => 'AgentReplySurface($surfaceId)';
}
