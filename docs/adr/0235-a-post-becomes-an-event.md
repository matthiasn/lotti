# ADR 0235: An Imported Post Becomes an Event by Being Linked From It

- Status: Proposed
- Date: 2026-12-29
- Concepts: [Events](../../knowledge/features/events.md#from-a-post),
  [Time tunnel](../../knowledge/features/time_tunnel.md#imported-posts)

## Context

A post from years ago is often the only thing in the journal about a trip. The
user has the photos of it on their phone and still knows how it was. An event
holds all of that, a post does not. The phone may hold tens of thousands of
photos, and nothing of them may leave it.

## Decision

1. **The post stays what was imported.** The event is an entry of its own that the
   post is linked from, so it is still clear what came from the network, another
   import finds the post again, and deleting the event leaves the post.
2. **The photos of the post become photos of the event.** They are linked from both.
   The first one is the cover until the user picks another. This narrows point 5 of
   [ADR 0230](0230-imported-social-posts-are-entries.md): an agent of the event may
   see these photos, as the user put them there. The text of the post still
   goes to no model.
3. **The photo library is asked by date, on the device.** Two weeks before and after the
   post are read. The app suggests the run of days with many photos that the post
   belongs to. It looks for no faces and sends nothing. On Android the day a photo
   was taken counts, not the day the file came to the phone.
4. **The chosen photos say when the event was**: from the first to the last. Without
   any it is at the time of the post. The event is completed and as private as the post.
5. **Voice notes are recorded on the post**, before there is an event. So one is never lost
   with a sheet that is closed, and saving links it from the event too.
6. **The next post of the same trip is offered that event.** It is one that already holds a
   post, at most three days apart and 50 km away, or one day apart where a place is not
   known. A user who has written about a day in an event of their own is not asked.
7. **In the time tunnel the event stands for its posts.** They are back when they are taken
   out of it, when it is deleted, or while it is private and hidden.

## Consequences

- An event of more than a day counts as no recorded time. The planner would
  otherwise read a trip of five days as a hundred hours.
- Saving the event sends no photo to a model. If its category analyses photos on
  its own and the event has an agent, the catch-up at the next start of the app
  does so with these photos too, as with any photo of an event that has no
  analysis yet.
- Linux and Windows have no photo library. There the sheet has no photos until
  a folder can be read.
