# ADR 0244: A Video of a Picked Moment Comes Along

- Status: Proposed
- Date: 2026-12-30
- Concepts: [Events](../../knowledge/features/events.md#from-a-moment), [Videos](../../knowledge/features/journal/videos.md)

## Context

[ADR 0240](0240-an-event-of-a-picked-moment-waits-for-a-yes.md) left the videos of a
moment out (decision 8). Since [ADR 0229](0229-a-video-is-an-entry-of-its-own.md) a video
is an entry with its own copy, preview picture and sync, and an event shows it on its
timeline. Leaving it out now loses a part of the moment without saying so.

## Decision

1. **A video of a moment is treated as its photos are.** It is offered in the draft, can
   be left out there, and is imported when the event is saved. One that cannot be read is
   counted with the photos.
2. **It is imported by its copy.** Picking the same moment twice stores a video twice, as
   it does a photo. So a video that was deleted can be picked again.
3. **The rest of decision 8 stands**: a workout is a line of text.

## Consequences

- A video above the limit of the sync server stays on the device, as any other does.
- No agent reads a video, with or without a yes to the event.
