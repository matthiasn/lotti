/// Who reads a rendered pull request section.
enum PullRequestContextAudience {
  /// The coding prompt: it may see a stale pull request's last known state,
  /// labelled as such, because nothing is proposed from it.
  codingPrompt,

  /// The task agent's wake: it sees a pull request's state only when it is
  /// current, because what it reads can become a checklist suggestion
  /// (`SuggestRequiresRefresh` in `specs/tla/PullRequestSnapshot.tla`).
  taskAgent,

  /// The companion answering about a pull request her chat showed: it sees
  /// what the device last stored, in full whatever its state, since she
  /// proposes nothing from it and GitHub is never asked at question time.
  companion,
}

/// A task's linked pull requests as prompt context.
///
/// The port prompt builders depend on; the github feature implements it, so
/// the AI and agent features render pull requests without depending on
/// GitHub.
abstract interface class PullRequestContextSource {
  /// The task's pull requests, refreshed now, rendered for [audience]; empty
  /// when the task has none or this device holds no GitHub token.
  ///
  /// For the task agent this is the read [refreshOpenFor] makes: one stored
  /// as merged is not asked of GitHub again, and one merged or closed waits
  /// for its summary, so the wake starts from what the pull request did.
  Future<String> contextFor(
    String taskId, {
    required PullRequestContextAudience audience,
  });

  /// The task's pull requests rendered for the task agent, each one not yet
  /// merged read from GitHub again now — the agent's
  /// `refresh_pull_requests` tool, for one whose refresh failed as the wake
  /// started. A merge is final, so a pull request stored as merged is shown
  /// as stored, without asking GitHub.
  Future<String> refreshOpenFor(String taskId);
}
