/// A skill's text for a task document, generated and not yet saved.
class SkillDocumentDraft {
  const new({required this.markdown, this.summary});

  /// The document's complete, copy-ready text.
  final String markdown;

  /// What the text is, in a sentence or two; null when the model gave none.
  final String? summary;
}

/// Why no model can write a document skill's text.
enum DocumentModelProblem {
  /// The skill names no model and the task's profile has no high-end model.
  noHighEndModel,

  /// The skill's own model, or its provider, is gone from this device.
  assignedModelUnavailable,
}

/// Thrown before any call when no model can write a skill's text: the
/// writer is never switched to another model the user did not choose.
class DocumentModelUnavailable implements Exception {
  const new(this.problem);

  final DocumentModelProblem problem;

  @override
  String toString() => 'DocumentModelUnavailable(${problem.name})';
}
