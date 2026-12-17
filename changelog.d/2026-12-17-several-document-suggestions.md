### Fixed
- **Asking the task agent for several documents at once produced only the
  first.** A request for, say, three coding prompts got one suggestion, and the
  agent reported that it could not do the rest. It now suggests each document
  on its own card, in one go.
- **A document edited by hand lost the line that says what it holds.** The
  line under a document's title in the task's Documents section came only from
  a writing skill, so after a manual edit the row fell back to the version and
  its age. A new line is now written automatically after you save an edit, a
  first text you wrote yourself, or a restore, and it syncs to your other
  devices. It uses the model of the task's AI profile, and only in a category
  where automatic inference is switched on; other tasks are left as before.
  The switch's description in the category settings now says so.
