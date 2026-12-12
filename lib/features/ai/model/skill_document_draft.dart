/// A skill's text for a task document, generated and not yet saved.
class SkillDocumentDraft {
  const new({required this.markdown, this.summary});

  /// The document's complete, copy-ready text.
  final String markdown;

  /// What the text is, in a sentence or two; null when the model gave none.
  final String? summary;
}
