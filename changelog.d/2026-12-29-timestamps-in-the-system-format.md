### Fixed
- **Dates and times follow your system's region, not its language.** A Mac or
  iPhone set to English with the Region set to Germany showed `12/29/2026
  20:51`. It now shows `29.12.2026, 20:51`, the way the rest of the system
  writes it, and follows the 24-hour setting too. On Linux, `LC_ALL` decides,
  then `LC_TIME`, then `LANG`. Time recordings in a linked timeline no longer
  always use a 24-hour clock.
- **An entry's timestamp tells you the whole time.** Tap it, and the date and
  time sheet opens with the full date, the seconds and the timezone.
- **Changing only one end of an entry's time leaves the other alone.** Saving a
  new end used to cut the seconds off the start, and the other way round.
