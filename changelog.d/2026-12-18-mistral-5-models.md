### Added
- **Mistral 5 Nano and Mistral 5 Flash can be picked for Mistral.** Both
  previews show up in the Mistral provider's model list, with vision and
  tools. They always think before answering, so their thinking level offers
  low and high but no off, and Lotti leaves the temperature to Mistral, which
  turns down any other value for these models. No profile uses them by
  default.

### Fixed
- **A goal's coach no longer says it did something it didn't.** When its
  reply told you it had proposed a change, remembered something or put up a
  banner without actually doing it, the coach now takes one more step to do
  it. Some models, Mistral 5 among them, used to drop everything after the
  first action.
