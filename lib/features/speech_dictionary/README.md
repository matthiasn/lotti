# Speech dictionary

The speech dictionary is the user's own vocabulary — names, places, product
and project jargon — that speech recognition keeps getting wrong. It is one
list for the whole app, and each term knows where it belongs.

## What it does for the user

- **Adds a word once.** A term is entered once and used for every recording it
  applies to, on every device.
- **Keeps niche words where they belong.** A term can be limited to some areas;
  with none chosen it applies everywhere. A word from one project never
  is suggested for a recording about another.
- **Remembers how a word gets misheard.** Each term can list the spellings it
  tends to come out as. The user can type them, and each correction the user
  accepts is added; a rejected one is removed. They help recognise the term.
- **Suggests corrections, never makes them.** The text shows what was heard.
  Where a term may have been misheard, the recording shows the original, the
  replacement and the words around it, and the user accepts or rejects each
  one. The recording's summary waits for the last answer.
- **Is editable from the text itself.** Selecting a word in the editor and
  choosing *Add to Dictionary* adds it for that entry's area.
- **Keeps what the areas held before.** Terms that were kept on areas are
  carried over automatically, limited to those areas.

## What it owns

The dictionary entry's identity and scope rules, the repository that edits and
learns entries, the migration from the areas' old lists, and the settings pages
that list and edit entries.

It does not own transcription or the summary call — those live in
[ai](../ai/README.md), which reads the entries that reach a recording — nor
the editor's selection menu, which lives in [speech](../speech/README.md).

## Where the code lives

```text
lib/features/speech_dictionary/
├── domain/       term identity, scope, misheard forms
├── repository/   edits, the editor's add, learning
├── services/     migration from the areas' lists
├── state/        entry streams and the editor controller
└── ui/pages/     the settings list and details pages
```

## How it works

How entries sync, how the migration avoids undoing edits, and how a
correction is proposed and decided are documented in the knowledge
bundle:

**→ [knowledge/features/speech/dictionary.md](../../../knowledge/features/speech/dictionary.md)**
