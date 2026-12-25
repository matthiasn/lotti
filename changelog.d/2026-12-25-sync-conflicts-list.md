### Changed
- **The list of sync conflicts tells you what it is about.** Each entry is now
  one row, however many of your devices changed it. The row shows its name and
  what each device says, for example "In progress" on this phone and "Blocked"
  on your Mac, and names whatever else differs. Until now, every row looked
  the same: a type, a time and an ID.
- **A private entry stays private in the list of sync conflicts.** While
  private entries are hidden, it only shows that there is a conflict, and on
  which devices.

### Fixed
- **Sync conflicts show a category by its name.** Until now, the page of a
  conflict showed the internal ID of the category.
- **Conflicting names of people, goals and documents are shown.** When two
  devices renamed the same one differently, the page of the conflict said that
  nothing differs. It now shows both names, and "Combine" can take either.
