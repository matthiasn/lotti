### Fixed
- **A document's history now matches on every device.** When the same chat
  change wrote a document version on several devices before they synced,
  and one of them then removed its copy, the devices could disagree for good
  about whether that version was still there. They now settle on the same
  answer.
