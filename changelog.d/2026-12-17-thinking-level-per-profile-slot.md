### Changed
- **Each model in an inference profile now has its own thinking level.** Under
  a slot whose model can think, the profile form shows a *Think before
  answering* switch (DeepSeek V4.1 Flash on Melious and Mistral, Mistral Small
  and Medium) or a *Thinking level* (Mistral Large 4, Gemini 3). The same model
  can now think in one profile and answer straight away in another, without a
  second copy of the model. The model's own settings now only say whether it is
  *Capable of thinking*; its thinking controls moved to the profile.
- **The profile's "Thinking" slot is now called "Default model".** Agents wake
  on it, and the chat and audio post-processing slots fall back to it, whether
  it thinks or not. "Thinking (High-End)" is now "High-end model".

### Fixed
- **Task agents on DeepSeek V4.1 Flash via Melious were several times slower
  than on Mistral.** Lotti sent no thinking setting, so Melious let the model
  think on every turn while Mistral never did. Lotti now sends the profile's
  setting to both: with thinking off, a Melious wake took 1.4–3.5 s instead of
  4.8–7.6 s in our runs. Thinking is off unless you switch it on in the profile.
