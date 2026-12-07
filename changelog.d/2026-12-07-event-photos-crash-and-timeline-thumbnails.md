### Fixed
- **Opening an event with many photos no longer crashes the app on a
  phone.** The event's timeline loaded every linked photo at full camera
  resolution, all at once, whether it was on screen or not — forty photos
  held close to two gigabytes of memory, and iPhone and Android closed the
  app the moment the event opened. Each photo is now loaded at the size it
  is shown, which takes a small fraction of that.

### Changed
- **Photos on an event's timeline show the whole picture, with what it
  shows beside it.** A timeline photo used to be a wide strip that cut off
  the top and bottom of the picture, with its caption underneath. It is now
  a thumbnail of the full photo — wider for a landscape shot, taller for a
  portrait one — with the one-line description from its analysis to the
  right. Tapping it still opens the full analysis, and the rest of the row
  still opens the photo's entry.
