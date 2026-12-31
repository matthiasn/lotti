/// What a task document can be written from besides the task itself, its
/// log included, which every writing call reads. The names are stored on
/// the version ([name]) and are the user's choice on a proposed document's
/// review card.
enum DocumentSource {
  /// The tasks linked to the task.
  linkedTasks,

  /// The knowledge of the task's category.
  categoryKnowledge,

  /// The task's pull requests, refreshed from GitHub — for a spec.
  pullRequests,

  /// The task's project: its state and its project agent's latest summary,
  /// both read on this device.
  project;

  /// The sources named in [names]; unknown names are skipped, so a version
  /// written by a newer client still reads.
  static Set<DocumentSource> fromNames(Iterable<Object?> names) => {
    for (final name in names)
      for (final source in values)
        if (source.name == name) source,
  };
}

/// A skill's text for a task document, generated and not yet saved.
class SkillDocumentDraft {
  const new({
    required this.markdown,
    this.summary,
    this.oneLiner,
    this.sources = const {},
    this.modelId,
  });

  /// The document's complete, copy-ready text.
  final String markdown;

  /// What the text is, in a sentence or two; null when the model gave none.
  final String? summary;

  /// The document in one sentence, for the task's document row; null when
  /// the model gave none.
  final String? oneLiner;

  /// The sources the call actually read besides the task: those it was
  /// allowed that held something.
  final Set<DocumentSource> sources;

  /// The provider's id of the model that wrote it.
  final String? modelId;
}

/// What a model said a document's text is, for a version written by hand;
/// either part is null when it gave none.
typedef DocumentTextSummary = ({String? oneLiner, String? summary});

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
}
