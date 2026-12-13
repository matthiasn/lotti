### Changed
- **One way to start a document, and writing controls that look like the
  rest of the app.** A task's Documents card now has a single +, which opens
  one New document sheet. The agent writes it with general writing unless
  you pick another skill, from what you say it should cover; "Write it
  yourself", the last choice, lets you type the text instead. The
  proposed-document card and the sheet share one small set of text sizes,
  the skill and model fields look alike, and sources are toggle chips
  instead of loose checkboxes.

### Added
- **Show the writing model the task's images.** When the chosen model can
  see images, the task's images appear under Sources as thumbnails; the ones
  you pick, up to five, are sent with the writing call. None are picked by
  default, and a text-only model does not offer them.

### Fixed
- **A document's one-liner no longer just repeats its title, and is no
  longer cut off.** The writing call now asks for one or two sentences on
  what the document holds, never its title again; a one-liner that only
  repeats the title is not shown, also for documents already written. In
  the Documents list it gets up to three lines instead of one.
