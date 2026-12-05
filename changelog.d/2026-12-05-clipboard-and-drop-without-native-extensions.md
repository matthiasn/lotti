### Changed
- **Pasting, copying pictures and dropping files now use lighter,
  better-maintained building blocks.** The app no longer bundles a large
  native clipboard and drag-and-drop library, which also makes the Flathub
  build simpler. A few things behave differently: pasting a picture takes the
  one picture on the clipboard rather than several at once; on Linux, copying
  an image entry puts the image file on the clipboard, which pastes into file
  managers and most editors; and dropping files onto an entry works on macOS,
  Windows, Linux and Android, but no longer on iPhone and iPad. Dragging
  checklist items starts as soon as you move the mouse on desktop and after a
  long press on touch screens, as before.
