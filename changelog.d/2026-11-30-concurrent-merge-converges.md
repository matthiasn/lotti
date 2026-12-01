### Fixed
- **Every device now ends with the same task document, pull request and
  deleted entry.** When three devices changed one of them at about the same
  moment, or one device's clock was behind, two devices could keep different
  titles (or comment counts) for good. An edit is now always stamped after
  the version it edits, and ties between simultaneous edits are settled by
  their content, so the order in which edits arrive no longer matters.
