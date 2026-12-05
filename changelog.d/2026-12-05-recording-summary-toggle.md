### Fixed
- **Recordings transcribed by Gemini and other listening models stopped
  getting a summary.** The profile form had no switch for the recording
  summary and turned it off every time a profile was saved, so only
  speech-to-text engines such as Voxtral and Whisper, which always summarize,
  kept doing it. Profiles now show a "Summarize Recording" switch, on for new
  profiles, saving keeps it as set, and the next start switches it back on in
  every profile once. Switched off, it now stops summaries on every engine,
  Voxtral and Whisper included.
