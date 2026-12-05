import 'package:openai_dart/openai_dart.dart';

/// Accumulates tool call chunks from streaming responses into complete tool calls.
///
/// This class handles the complexity of assembling tool calls that are streamed
/// in multiple chunks, tracking them by ID or index, and producing the final
/// list of complete tool calls.
///
/// It does not log: it runs once per streamed chunk. A caller logs the
/// outcome instead — [count] accumulated against [toToolCalls] kept.
class ToolCallAccumulator {
  final _toolCalls = <String, _AccumulatedToolCall>{};
  var _counter = 0;

  /// Process a chunk from the streaming response and accumulate any tool calls.
  void processChunk(ChatDelta? delta) {
    final toolCalls = delta?.toolCalls;
    if (toolCalls == null) return;

    // Special handling: if we receive multiple named tool calls in one chunk
    // all with the same index, they are complete tool calls rather than
    // chunks. Nameless ones are fragments of a call and take the normal path.
    if (toolCalls.length > 1 &&
        toolCalls.every(
          (tc) =>
              tc.index == 0 &&
              tc.function?.arguments != null &&
              _hasName(tc.function),
        )) {
      toolCalls.forEach(_addCompleteToolCall);
    } else {
      // Normal streaming chunk processing
      toolCalls.forEach(_processToolCallChunk);
    }
  }

  /// Add a complete tool call (not chunked).
  void _addCompleteToolCall(
    ToolCallDelta toolCallChunk,
  ) {
    final explicitId = toolCallChunk.id;
    final hasExplicitId = explicitId != null && explicitId.isNotEmpty;
    final toolCallId = hasExplicitId ? explicitId : _nextSyntheticToolCallId();
    _toolCalls[toolCallId] = _AccumulatedToolCall(
      index: toolCallChunk.index,
      functionName: toolCallChunk.function?.name ?? '',
      functionArguments: toolCallChunk.function?.arguments ?? '',
    );
  }

  /// Process a single tool call chunk, either starting a new tool call or
  /// continuing an existing one.
  void _processToolCallChunk(
    ToolCallDelta toolCallChunk,
  ) {
    final explicitId = toolCallChunk.id;
    final hasExplicitId = explicitId != null && explicitId.isNotEmpty;

    if (hasExplicitId && _toolCalls.containsKey(explicitId)) {
      // Continuation chunk that repeats the same explicit ID — append rather
      // than overwriting the accumulated state.
      _appendToToolCall(explicitId, toolCallChunk);
    } else if (hasExplicitId || _hasName(toolCallChunk.function)) {
      // This is a new tool call. An empty name is no name: some
      // OpenAI-compatible servers send `"name": ""` on every continuation.
      final toolCallId = hasExplicitId
          ? explicitId
          : _nextSyntheticToolCallId();
      _startNewToolCall(toolCallId, toolCallChunk);
    } else {
      // A continuation: the call at its index, else the most recent one.
      _continueByIndex(toolCallChunk);
    }
  }

  /// Start a new tool call entry.
  void _startNewToolCall(
    String toolCallId,
    ToolCallDelta chunk,
  ) {
    _toolCalls[toolCallId] = _AccumulatedToolCall(
      index: chunk.index,
      functionName: chunk.function?.name ?? '',
      functionArguments: chunk.function?.arguments ?? '',
    );
  }

  /// Continue the tool call at the chunk's index, or the most recent one
  /// when no call holds that index.
  void _continueByIndex(ToolCallDelta chunk) {
    final key =
        _toolCalls.entries
            .where((e) => e.value.index == chunk.index)
            .firstOrNull
            ?.key ??
        _toolCalls.keys.lastOrNull;
    if (key != null) _appendToToolCall(key, chunk);
  }

  /// Append chunk data to an existing tool call.
  void _appendToToolCall(
    String key,
    ToolCallDelta chunk,
  ) {
    final existing = _toolCalls[key]!;

    if (chunk.function != null) {
      _toolCalls[key] = existing.copyWith(
        functionName: _hasName(chunk.function) ? chunk.function!.name : null,
        functionArguments: chunk.function!.arguments != null
            ? existing.functionArguments + chunk.function!.arguments!
            : null,
      );
    }
  }

  /// Convert accumulated tool calls to a list of [ToolCall].
  ///
  /// Only includes tool calls with valid (non-empty) arguments; the
  /// difference to [count] is how many were skipped.
  List<ToolCall> toToolCalls() {
    final validToolCalls = <ToolCall>[];

    for (final entry in _toolCalls.entries) {
      final toolCall = entry.value;

      if (toolCall.functionArguments.isEmpty) {
        continue;
      }

      validToolCalls.add(
        ToolCall(
          id: entry.key,
          type: 'function',
          function: FunctionCall(
            name: toolCall.functionName,
            arguments: toolCall.functionArguments,
          ),
        ),
      );
    }

    return validToolCalls;
  }

  /// Check if any tool calls have been accumulated.
  bool get hasToolCalls => _toolCalls.isNotEmpty;

  /// Get the number of accumulated tool calls.
  int get count => _toolCalls.length;

  static bool _hasName(FunctionCallDelta? function) =>
      function?.name?.isNotEmpty ?? false;

  String _nextSyntheticToolCallId() {
    String id;
    do {
      id = 'tool_${_counter++}';
    } while (_toolCalls.containsKey(id));
    return id;
  }
}

/// Internal data class representing an accumulated tool call.
class _AccumulatedToolCall {
  const new({
    required this.index,
    required this.functionName,
    required this.functionArguments,
  });

  final int index;
  final String functionName;
  final String functionArguments;

  _AccumulatedToolCall copyWith({
    String? functionName,
    String? functionArguments,
  }) {
    return _AccumulatedToolCall(
      index: index,
      functionName: functionName ?? this.functionName,
      functionArguments: functionArguments ?? this.functionArguments,
    );
  }
}
