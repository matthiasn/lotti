/// The `## Summary` section of a generated prompt, up to its `## Prompt` (or,
/// for a document skill, `## Document`) section or the end. Only a
/// second-level heading counts: `### Document` is part of the text.
final RegExp generatedPromptSummarySection = RegExp(
  r'(?<!#)##\s*Summary\s*\n+([\s\S]*?)(?=(?<!#)##\s*(?:Prompt|Document)\s*\n|$)',
  caseSensitive: false,
);

/// What a generated prompt says of itself in a line or two: its `## Summary`
/// section, else its first line — a response that did not follow the format
/// still gets a summary rather than none.
///
/// One reading for every surface that shows a prompt before it is opened:
/// the task page's prompt card, and the companion chat's preview of it.
String generatedPromptSummary(String response) =>
    generatedPromptSummarySection.firstMatch(response)?.group(1)?.trim() ??
    response.split('\n').first.trim();

/// The `## One-liner` section of a generated document, up to the next
/// second-level heading.
final RegExp _generatedDocumentOneLinerSection = RegExp(
  r'(?<!#)##[ \t]*One[- ]liner[ \t]*\n([\s\S]*?)(?=\n[ \t]*##[ \t]|$)',
  caseSensitive: false,
);

/// The one sentence a generated document gives of itself, or null when it
/// gave none.
String? generatedDocumentOneLiner(String response) {
  final line = _generatedDocumentOneLinerSection
      .firstMatch(response)
      ?.group(1)
      ?.trim();
  return line == null || line.isEmpty ? null : line;
}

/// The `## Prompt` (or `## Document`) section of a generated text, to its end.
/// A trailing body heading still introduces a section after the model
/// response has been trimmed. Its empty body must stay empty.
final RegExp _generatedPromptBodySection = RegExp(
  r'(?<!#)##\s*(?:Prompt|Document)[^\S\r\n]*(?:\r?\n|$)([\s\S]*)',
  caseSensitive: false,
);

/// The text a generated prompt is for — what gets copied: its `## Prompt`
/// or `## Document` section, else the whole response, so a response that did not follow the
/// format is still copied whole.
String generatedPromptBody(String response) =>
    _generatedPromptBodySection.firstMatch(response)?.group(1)?.trim() ??
    response;
