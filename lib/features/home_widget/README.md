# Home screen widgets

iOS home screen widgets for capturing and for seeing today at a glance.

## What it does for the user

The widgets are off until *Home screen widgets* is turned on (Settings →
Config flags). While it is off the app hands them no numbers and no
companion, they say where to turn them on, and their taps only open the app.

- **Capture** (medium): one tap starts a voice recording, a note, a photo
  import or a task. A task starts in the category the task list was last
  filtered to, when that is a single one, with that category's agent
  assigned. Voice is the primary button: with the companion's chat on it
  opens her already listening, so what you say can become a task; without
  it, it records a plain voice note. With the Companion on, each
  button shows her holding up its tool, drawn after the app's own icon for
  that kind of entry, in a different outfit per button.
- **Tasks due** (small and medium): the open tasks due by today, split into
  overdue and today. With *Task titles in widgets* on (Settings → Config
  flags, off by default) the medium size lists the three due longest, each
  opening its task, and says how many more there are.
- **Habits today** (small): a ring of how many of today's habits are done. A
  tap opens the habits.

The widgets use the app's colors, type and card shapes in light and dark. With
the Companion on, the one the user chose appears in the other widgets too:
beside the tasks, inside the ring when every habit is done, and wherever a
widget has only a sentence to say.

Private tasks and habits are never counted. Widgets show what the app last
wrote. It writes tomorrow's numbers too, so the first look after midnight is
right; a day later they ask for Lotti to be opened.

## What it owns

`model/` (the snapshot and the tap links) and `service/` (building and writing
the snapshot, drawing the companion's portraits). The app-side wiring is
`lib/beamer/home_widget_host.dart`; the widgets are SwiftUI in
`ios/LottiWidgets`, with the design tokens they use in `LottiTheme.swift` and
its asset catalog.

See [the concept](../../../knowledge/features/home_widget.md) for how it works.
