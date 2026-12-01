### Fixed
- **Banners and agents look the same on every device.** When devices synced
  out of order, a snoozed or dismissed-for-today banner could stay hidden on
  one device and show on another, and an agent paused on one device and
  resumed on another at the same moment could end up paused on some devices
  and running on others. Every device now settles on the same state.
