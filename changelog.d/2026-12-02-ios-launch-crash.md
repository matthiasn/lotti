### Fixed
- **Lotti no longer crashes on launch on iPhone and iPad running iOS 27.**
  Since 1.1.115 the app closed the moment it was opened, before showing
  anything. Those versions were the first built with Apple's newest tools,
  and iOS 27 refuses to start an app built with them unless it sets up its
  window the current way. Lotti now does, and opens again.
