# ADR 0243: Only what was ticked leaves an event

- Status: Accepted
- Date: 2026-12-30

## Context

An event holds photos, notes, voice memos, places and people. The user wants to
send its best part to somebody who does not use Lotti: as a page to print or
mail, or as pictures for the story of a social app.

Much of what an event holds was never meant for others. A photo file says where
and when it was taken. A note typed at home afterwards carries the address of
the home. An analysis describes a photo in the words of a model. And a map needs
tiles from a server.

## Decision

- **The user ticks what goes out, and sees the pages while doing so.** The
  sheet draws them with the same code as the file. Nothing is written before the
  button is pressed, and a sheet closed while the files are made hands over none.
- **It opens with little ticked:** one photo of each stop, the user's own notes,
  and the report if the user has closed it. Private entries, words that were
  said or imported, people, and everything recorded after the event start
  unticked. A private photo is only ever ticked by itself, never by *All*.
- **A place is shown only with something ticked that was recorded there**, while
  the event ran, and never one known only roughly.
- **What a model wrote about a photo is not offered.** The summary of a voice memo
  is, unticked, in place of its transcript.
- **The pages are pictures.** Photos are drawn into them and encoded again, so no
  file from the camera, with its place and time, is handed over. A PDF is one JPEG
  to a page.
- **Everything is made on the device.** Only the map asks a server, for the same
  OpenStreetMap tiles as every other map in the app. Without them the page is laid
  out without a map.
- **One A4 page if it fits, more if not.** Photos and columns are made smaller
  down to a limit. After that there are more pages, and the sheet says how many
  photos fewer would fit on one. Nothing ticked is left out.

## Consequences

- The text of a PDF cannot be selected or searched. Text would need the fonts for
  every script and emoji inside of the file.
- No package for PDF files is needed: a page that is one picture takes some
  seventy lines.
- What is seen is what is sent, in every language and on every platform.
- A later way of sharing, with other people in Lotti, starts from the same choice
  but is a decision of its own.

## Related

- [ADR 0228](0228-an-event-is-completed-without-a-report.md)
- [`knowledge/features/events.md`](../../knowledge/features/events.md)
