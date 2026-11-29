### Changed
- **Sync always runs in the background worker.** Receiving from your other
  devices, decrypting and catching up run outside the interface, which only
  applies what arrives, so a large catch-up asks less of it. The experimental
  "Background sync worker" switch in Settings → Advanced is gone, because
  there is nothing left to switch.

### Fixed
- **The Matrix Stats counters for applied, skipped and conflicting entries
  stayed at zero with the background sync worker on.** They now count every
  entry your device applies again, including entries that arrive together in
  one bundle.
- **A changed sync password that could not be saved on the device could lock
  you out of sync.** With the background sync worker on, the new password was
  kept on the server even when saving it locally failed, so the next start
  could not log in. Lotti now tries to change the server password back when
  that happens, and logs it if that fails too.
