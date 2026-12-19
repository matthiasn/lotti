### Fixed
- **A goal's coach said a check-in was empty when its transcript was right
  there.** The coach reads each check-in as a short summary. When that summary
  could not be written — the model call failed, or you asked in the chat before
  it ran — the coach was told only that a check-in existed, and its report said
  there was nothing in it to quote. It now reads such a check-in in your own
  words. A recording that has no transcript yet is named as one it cannot read
  yet, instead of being left out as if you had not checked in.
