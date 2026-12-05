### Fixed
- **On Gemini 4 models, an agent that read before it acted never finished.**
  Updating a document, for one, reads it first and writes the new version in
  the next step, and Gemini 4 refused that second step because the app handed
  back the read in a form older Gemini models accepted and Gemini 4 rejects.
  The app now sends tool results the way Gemini 4 expects, so document updates
  and every other multi-step agent action complete.
