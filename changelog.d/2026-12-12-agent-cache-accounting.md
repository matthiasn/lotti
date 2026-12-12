### Fixed
- **Agent token usage now distinguishes missing cache data from zero hits.**
  Gemini and OpenAI calls report cached tokens when available. The hit rate
  uses only requests with cache data, so older gaps no longer lower it.
