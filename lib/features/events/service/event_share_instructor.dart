import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:openai_dart/openai_dart.dart';

const editSummaryToolName = 'edit_summary';

/// What the model can ask for. The names are only ever read by it and by
/// [parseSummaryEdits].
const _actions = [
  'show_photos',
  'hide_photos',
  'show_texts',
  'hide_texts',
  'show_map',
  'hide_map',
  'show_report',
  'hide_report',
  'show_people',
  'hide_people',
  'zoom_into_photo',
  'crop_photo',
  'show_whole_photo',
  'show_caption',
  'hide_caption',
  'move_stop',
];

const editSummaryTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: editSummaryToolName,
    description: 'Changes what is in the summary of an event.',
    parameters: {
      'type': 'object',
      'properties': {
        'changes': {
          'type': 'array',
          'description':
              'What the person asked for, in the order they said it. Empty '
              'when it is none of the actions.',
          'items': {
            'type': 'object',
            'properties': {
              'action': {'type': 'string', 'enum': _actions},
              'photos': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': 'Handles of photos, such as P3.',
              },
              'texts': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': 'Handles of texts, such as T2.',
              },
              'unclear': {
                'type': 'boolean',
                'description':
                    'True when it is about one photo and more than one could '
                    'be meant. Then photos has all that could be, or none '
                    'when any could.',
              },
              'spot': {
                'type': 'string',
                'description':
                    'For zoom_into_photo and crop_photo: what they want to '
                    'see, in their own words and language.',
              },
              'stop': {
                'type': 'string',
                'description': 'For move_stop: the stop to move, such as S2.',
              },
              'before': {
                'type': 'string',
                'description':
                    'For move_stop: the stop it goes before. Leave it out to '
                    'put it at the end.',
              },
            },
            'required': ['action'],
          },
        },
      },
      'required': ['changes'],
    },
  ),
);

const editSummarySystemMessage =
    'A person puts together a summary of an event from their photos and texts, '
    'and says what to change. Turn what they said into changes and call '
    '$editSummaryToolName exactly once.\n'
    'You see the stops of the event in order, each with its photos and texts '
    'by handle, when each was recorded, and whether it is in the summary now. '
    'You do not see what is on a photo or what a text says.\n'
    'Use only handles you were given. "The first photo", "the last three", a '
    'time, or the name of a stop tell which are meant. "This one", "that '
    'image", or what is on a photo do not: set unclear then, and never pick '
    'one yourself.\n'
    '"Only these" means: show them and hide the others that are in.\n'
    '"Zoom in", also with "and out again", is zoom_into_photo. "Zoom out" by '
    'itself is show_whole_photo. "Crop" or "cut" is crop_photo.\n'
    'The words that go with one photo, its description or little summary, are '
    'its caption. The summary or the report of the whole event is the '
    'report.\n'
    'Do nothing they did not ask for.';

/// The handles of one request. The ids of entries do not leave the device.
typedef EventShareHandles = ({
  Map<String, String> photos,
  Map<String, String> texts,
  Map<String, String> stops,
});

/// What the model is given, and what its handles stand for: what the user
/// [said], the names they gave the stops, and of each entry only when it was
/// recorded and whether it is in.
///
/// Nothing of a private entry is in it, not even that there is one.
({String prompt, EventShareHandles handles}) editSummaryPrompt(
  String said, {
  required EventShareSource source,
  required EventShareChoice choice,
}) {
  final photos = <String, String>{};
  final texts = <String, String>{};
  final stops = <String, String>{};
  Map<String, Object> entry(
    String kind,
    EventShareItem item,
    Map<String, String> handles, {
    required bool isIn,
  }) {
    final handle = '${kind[0].toUpperCase()}${handles.length + 1}';
    handles[handle] = item.id;
    return {kind: handle, 'time': item.timeLabel, 'in': isIn};
  }

  final shown = [
    for (final stop in choice.ordered(source.stops))
      if (stop.items.where((it) => !it.isPrivate).toList() case final items
          when items.isNotEmpty)
        () {
          final handle = 'S${stops.length + 1}';
          stops[handle] = stop.id;
          return {
            'stop': handle,
            if (choice.names[stop.id]?.trim() case final name?
                when name.isNotEmpty)
              'name': name,
            'time': items.first.timeLabel,
            'photos': [
              for (final item in items)
                if (item.photoPath != null)
                  entry(
                    'photo',
                    item,
                    photos,
                    isIn: choice.photos.contains(item.id),
                  ),
            ],
            'texts': [
              for (final item in items)
                if (item.text != null)
                  entry(
                    'text',
                    item,
                    texts,
                    isIn: choice.texts.contains(item.id),
                  ),
            ],
          };
        }(),
  ];
  return (
    prompt: jsonEncode({
      'stops': shown,
      'map': choice.hasMap,
      if (source.report != null) 'report': choice.hasReport,
      if (source.people != null) 'people': choice.hasPeople,
      'said': said,
    }),
    handles: (photos: photos, texts: texts, stops: stops),
  );
}

/// The changes in [calls]. A handle that was not given is left out, and never
/// guessed at.
List<EventShareEdit> parseSummaryEdits(
  Iterable<ToolCall> calls, {
  required EventShareHandles handles,
  required EventShareChoice choice,
}) {
  final call = calls.firstWhereOrNull(
    (it) => it.function.name == editSummaryToolName,
  );
  if (call == null) return const [];
  final Object? decoded;
  try {
    decoded = jsonDecode(call.function.arguments);
  } on FormatException {
    return const [];
  }
  final changes = decoded is Map ? decoded['changes'] : null;
  if (changes is! List) return const [];
  return [
    for (final change in changes)
      if (change is Map) ..._editsOf(change, handles, choice),
  ];
}

Iterable<EventShareEdit> _editsOf(
  Map<dynamic, dynamic> change,
  EventShareHandles handles,
  EventShareChoice choice,
) {
  List<String> named(String key) => switch (change[key]) {
    final List<dynamic> all => all.whereType<String>().toList(),
    _ => const [],
  };
  final photos = [for (final it in named('photos')) ?handles.photos[it]];
  final texts = {for (final it in named('texts')) ?handles.texts[it]};
  final spot = switch (change['spot']) {
    final String spot => spot.trim(),
    _ => '',
  };

  /// One for each photo, or the question which one it is.
  Iterable<EventShareEdit> about(EventShareEdit Function(String id) edit) {
    if (change['unclear'] == true || named('photos').isEmpty) {
      final shown = [
        for (final id in handles.photos.values)
          if (choice.photos.contains(id)) id,
      ];
      return [
        AskWhichPhoto(
          photos.isNotEmpty
              ? photos
              : shown.isNotEmpty
              ? shown
              : handles.photos.values.toList(),
          edit,
        ),
      ];
    }
    return photos.map(edit);
  }

  Iterable<EventShareEdit> ticks({required bool on}) =>
      change['unclear'] == true || named('photos').isEmpty
      ? about((id) => TickPhotos({id}, on: on))
      : [TickPhotos(photos.toSet(), on: on)];

  return switch (change['action']) {
    'show_photos' => ticks(on: true),
    'hide_photos' => ticks(on: false),
    'show_texts' => [TickTexts(texts, on: true)],
    'hide_texts' => [TickTexts(texts, on: false)],
    'show_map' => const [ShowMap(on: true)],
    'hide_map' => const [ShowMap(on: false)],
    'show_report' => const [ShowReport(on: true)],
    'hide_report' => const [ShowReport(on: false)],
    'show_people' => const [ShowPeople(on: true)],
    'hide_people' => const [ShowPeople(on: false)],
    'zoom_into_photo' => about(
      (id) => FramePhoto(id, isCrop: false, name: spot),
    ),
    'crop_photo' => about((id) => FramePhoto(id, isCrop: true, name: spot)),
    'show_whole_photo' => about(ShowWhole.new),
    'show_caption' => about((id) => ShowCaption(id, on: true)),
    'hide_caption' => about((id) => ShowCaption(id, on: false)),
    'move_stop' => _moves(change, handles.stops),
    _ => const [],
  };
}

/// A stop that is not there moves nothing, and nothing is put before one.
List<EventShareEdit> _moves(
  Map<dynamic, dynamic> change,
  Map<String, String> stops,
) {
  final stop = stops[change['stop']];
  final before = change['before'];
  final isLast = before is! String || before.isEmpty;
  if (stop == null || !isLast && !stops.containsKey(before)) return const [];
  return [MoveStop(stop, before: isLast ? null : stops[before])];
}

/// Turns what the user says about the summary of an event into changes to it, on
/// the model of the event's profile. It proposes them, and does nothing.
class EventShareInstructor {
  const new({
    required this._repository,
    required this._resolveProfile,
    required this._categoryOf,
  });

  final CloudInferenceRepository _repository;
  final Future<ResolvedProfile?> Function(String eventId) _resolveProfile;
  final Future<String?> Function(String eventId) _categoryOf;

  /// Room for the thinking some models do first.
  static const _mostTokens = 4000;

  /// The profile of an event, if its model can do this.
  Future<ResolvedProfile?> profileOf(String eventId) async {
    final profile = await _resolveProfile(eventId);
    return profile?.thinkingModel?.supportsFunctionCalling ?? true
        ? profile
        : null;
  }

  /// What [said] asks for, or null without a model that can tell.
  Future<List<EventShareEdit>?> editsFor(
    String said, {
    required String eventId,
    required EventShareSource source,
    required EventShareChoice choice,
  }) async {
    final profile = await profileOf(eventId);
    if (profile == null) return null;
    final (:prompt, :handles) = editSummaryPrompt(
      said,
      source: source,
      choice: choice,
    );
    final answer = await _repository.generateToolCalls(
      prompt: prompt,
      systemMessage: editSummarySystemMessage,
      model: profile.thinkingModelId,
      provider: profile.thinkingProvider,
      temperature: 0.1,
      maxCompletionTokens: _mostTokens,
      geminiThinkingMode: GeminiThinkingMode.minimal,
      reasoningEffort: ReasoningEffort.minimal,
      tools: const [editSummaryTool],
      toolChoice: forcedToolChoiceFor(
        modelId: profile.thinkingModelId,
        toolName: editSummaryToolName,
      ),
      attribution: OneShotGenerationAttribution(
        workType: AiWorkType.textGeneration,
        categoryId: await _categoryOf(eventId),
      ),
    );
    return parseSummaryEdits(
      answer.toolCalls,
      handles: handles,
      choice: choice,
    );
  }
}
