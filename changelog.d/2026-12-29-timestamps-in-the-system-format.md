### Fixed
- **Dates and times follow your system's region, not its language.** A Mac or
  iPhone set to English with the Region set to Germany showed `12/29/2026
  20:51`. It now shows `29.12.2026, 20:51`, the way the rest of the system
  writes it, and follows the 24-hour setting too. On Linux, `LC_ALL` decides,
  then `LC_TIME`, then `LANG`; if that names no region (`C`, `POSIX`), your
  language does. Time recordings in a linked timeline no longer always use a
  24-hour clock.
- **Changing only one end of an entry's time leaves the other alone.** Saving a
  new end used to cut the seconds off the start, and the other way round. Only
  a start and end in the same minute are still saved to the whole minute.
- **A new time that could not be saved stays open to try again.** The sheet used
  to close as if it had worked.
