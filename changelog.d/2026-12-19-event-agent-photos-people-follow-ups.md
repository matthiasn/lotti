### Fixed
- **Photos added to an event before it had a category were never analysed.**
  Setting the category ran image analysis only when the category also started
  an event agent, although a photo added afterwards is analysed with no agent
  at all. Setting the category now analyses the photos the event already
  holds, and transcribes its voice memos, whenever the category's automatic
  inference covers them.

### Added
- **The event's agent card offers to analyse a photo that was missed.** As on a
  task, a photo whose analysis never ran, or failed, gets a row in the agent's
  card: confirm runs it in the light of the event, dismiss hides it. Nothing
  runs until you confirm.
- **The event agent can read who was with the event, and stops repeating
  follow-ups.** It looks up the names of the people on the event before
  writing about them, and it no longer suggests a follow-up task the event
  already has, one still waiting for you, or one you dismissed.
