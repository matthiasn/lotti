### Fixed
- **A change could fail to reach one of your devices for good.** When a
  device asked another device (not the one that made the change) to resend
  something it had missed, it could be told it already had it, and never
  asked again. Devices now only answer for changes they actually hold.
