# ADR 0245: A story of an event is a video, made in Dart

- Status: Accepted
- Date: 2026-12-31
- Amends: [ADR 0243](0243-only-what-was-ticked-leaves-an-event.md)

## Context

[ADR 0243](0243-only-what-was-ticked-leaves-an-event.md) made still pictures for a
story, one A4 page if everything fits, and offered nothing a model wrote about a
photo. In use, three things were missing:

- A story is a film. Still pictures in 9:16 also cut the sides off every photo
  taken with the phone held flat.
- One page with everything on it makes everything small.
- The one line that says what a photo shows is often just what somebody who was
  not there needs.

Making a video means encoding it. Apple's systems, Android and Windows each bring
an encoder of their own. On Linux there is none an app can rely on. FFmpeg would
bring one library and one licence question for each of the five systems.

## Decision

- **A story is one MP4 file without sound.** A photo that is wider than the screen
  moves past, so that all of it is seen, while the words stand still. Only what is
  wider than 16:9 is still cut at the sides. Slides fade into each other. How long one is up depends on how much there is to read.
- **The map is flown over.** The camera comes in from further out, rests at each stop
  while the way grows along with it, and ends where all of them are seen. Between two
  sights it takes the way of van Wijk and Nuij (2003), which goes up first on a long
  one, and it starts and stops softly. A flight takes 13 seconds at the most.
- **Lotti encodes it itself, in plain Dart:** H.264, constrained baseline profile,
  in `lib/logic/video/`. Slides only stand, move or grow as a whole, or fade, so the
  encoder is told how a picture moves and never searches for it. That is what makes it small
  enough to own and fast enough without the GPU.
- **A PDF has a front and pages behind it.** The front has the cover, the title,
  the report and a photo of each stop or the list of them. Behind it comes the map,
  then each stop with its photos large, its words and its times. The last photo
  closes it. Nothing is made smaller to fit on one page.
- **What a model wrote about a photo is offered, and starts unticked for each
  photo.** There is no switch for all of them: each one is read before it goes out.
  It goes only where its photo goes.

All else of ADR 0243 stands: the user ticks what goes out, sees it before, and
everything but the map tiles is made on the device.

## Consequences

- The same video on every system, and no new dependency.
- The encoder has to be right to the bit. Its tests hold checksums of streams that
  FFmpeg decoded to exactly the picture the encoder expected, and compare again
  where FFmpeg is installed.
- It is no encoder for filmed scenes: without a search for motion they come out
  large. Videos in an event are not part of the story.
- H.264 is covered by patents, of which some may still run in some countries. The
  encoders of the systems have the same standing; ours has no licence of its own.
  Should that become a problem, `eventStoryVideo` is the one place to put another
  encoder.
- Some apps may want a sound track, even a silent one. We have none until one is
  seen to.
- A flight asks the map server for the closer tiles on its way, some 30 of them, as
  soon as the story is looked at in the sheet. They stay in the cache for 90 days.
- Making a video takes seconds, not moments. The sheet shows how far it is, and
  closing it stops the work.

## Related

- [ADR 0244](0244-a-video-of-a-picked-moment-comes-along.md)
- [`knowledge/features/events.md`](../../knowledge/features/events.md)
