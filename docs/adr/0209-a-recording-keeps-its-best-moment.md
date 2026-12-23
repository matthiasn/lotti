# ADR 0209: A Recording Keeps Its Best Moment

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Best moment of a recording](../../knowledge/features/speech/best-moment.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md),
  [Planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

The time tunnel showed what happened, not what the user said about it. That is
all there: check-ins on goals and with people are recordings with a transcript
and a short summary. A summary is somebody else's words, though, and a whole
recording is too long to listen to while looking back. What the user told the
day's planner had no recording at all, since dictated audio was deleted once
its words were written down.

## Decision

1. **A recording keeps one best moment**: one or two sentences of it, copied
   word for word, and where they are in the audio when that is known. It sits
   on the recording (`AudioData.highlight`), so it syncs, is hidden and is
   deleted with it.
2. **It is chosen in the call that already reads the recording** for its
   summary, on the user's own provider. No call is made for it alone, and
   opening the tunnel makes none.
3. **Words that were not spoken are dropped.** A model that writes a nicer
   sentence gives no best moment.
4. **The user's choice is final.** They can pick another passage or take it
   away; after either, no agent chooses again.
5. **What the user tells about their day keeps its audio**, filed under that
   day. Only the planner can tell it from an instruction, so the audio waits
   until the planner has answered: it is kept when the planner sums up the day
   from it, and deleted when it does not.
6. **In the tunnel a check-in is a warm light, not an event.** Two of a week
   show their words. A talk that was strained or difficult never does by
   itself. A check-in gives its week no room; only the user's mark does.

## Consequences

- Check-ins from before this change have a summary and no best moment.
- Times come from the transcription. Of the speech services in use, Mistral's
  sends them. Elsewhere a best moment shows without a play button of its own,
  and the whole recording can be played.
- Summaries ask for a little more output per recording.
- Audio waiting for a *Retry* in the day chat is lost when the app closes. Its
  words stay in the chat.
- A build older than this one drops the best moment when it edits the
  recording. All devices of the current users update together.
