import 'package:lotti/features/ai/util/content_extraction_helper.dart';
import 'package:openai_dart/openai_dart.dart';

/// Reads a [ChatMessage]'s text whatever its role, for assertions that do not
/// care which subtype a message is.
extension ChatMessageText on ChatMessage {
  /// The message's text: a user message's text parts joined, an assistant's
  /// content (null for a tool-call-only turn), any other role's content.
  String? get text => switch (this) {
    SystemMessage(:final content) ||
    DeveloperMessage(:final content) ||
    ToolMessage(:final content) => content,
    UserMessage(:final content) =>
      ContentExtractionHelper.extractTextFromUserContent(content),
    AssistantMessage(:final content) => content,
  };
}
