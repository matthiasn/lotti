### Fixed
- **Loading the links of a very large set of entries at once no longer fails.**
  When many views asked for linked entries in the same instant — for example
  Daily OS preparing several days together — the combined request could exceed
  what the database accepts in one query and error out. The request is now
  split into batches, so every link still arrives.
