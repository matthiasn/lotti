### Changed
- **The day planner files new tasks in your real categories.** It now knows
  your categories by name, so a task it creates in the planning chat lands in
  the one that fits, and it says which when none clearly does.
- **Giving a task its first category starts that category's agent.** A task
  created without a category gets the category's default task agent once
  you pick one, as if it had been created there.
- **The day planner pushes back.** When what you ask works against the
  day, such as more work than time or a deadline left out, it still makes
  the change, then says what it costs and offers one alternative.
- **Tasks the planner makes show up in its reply.** Each one is a card
  under the reply, with its category right there to change, and a tap
  opens it. When the planner asks something with a few likely answers,
  it offers them as replies you can tap. A change it proposes to the plan
  shows under that reply too, to accept or reject there, and stays there
  with how you decided it.
- **The day chat and the day's blocks read quieter.** The planning chat is
  written in the same size as a task's own text, and the times inside the
  day's blocks look like the times on a task's timeline.
- **Hear the planner's replies, and see how it works.** Each reply in the
  day planning chat can be read aloud, and the chat's header opens the
  planner's internals.

### Fixed
- **The day chat no longer flickers open on a wide screen without a model.**
  It now opens by itself only once Daily OS has a model to answer it, and
  opening or closing it no longer reloads the day beside it.
