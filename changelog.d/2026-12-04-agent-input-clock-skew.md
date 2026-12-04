### Fixed
- **An agent could keep reading a source you had removed.** When the device
  that ran the agent's wake had a clock behind the one that first captured a
  note or task for it, the removal sorted before the capture and the agent
  kept the old content in its context on every device; a re-added source
  could likewise stay missing. Each removal or capture now sorts after
  everything the wake saw.
