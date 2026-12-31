# ADR 0242: Apple's Journaling Notification Opens Lotti

- Status: Proposed
- Date: 2026-12-30
- Concepts: [Events](../../knowledge/features/events.md#from-a-notification)

## Context

From iOS 26 on, the system reminds people to journal, often of a certain moment. The
user chooses in the Settings which journaling app a tap opens. An app is on that list
only if its `Info.plist` has `JSNotificationURLFormat`, which must be a universal link:
a web address whose site says that it belongs to the app. A scheme of the app's own does
not do.

## Decision

1. **The link is `https://matthiasn.github.io/lotti/moment?suggestion=<id>`.** The manual
   is on that host already, and it needs no server. Nobody sees the address.
2. **The host vouches for the app** with `/.well-known/apple-app-site-association` at its
   root. GitHub serves the root of the host from the repository `matthiasn.github.io`,
   not from this one:

   ```json
   {
     "applinks": {
       "details": [
         {
           "appIDs": [
             "SS586VG7L7.com.matthiasn.lotti",
             "SS586VG7L7.com.matthiasn.lotti.dev"
           ],
           "components": [{ "/": "/lotti/moment" }]
         }
       ]
     }
   }
   ```

3. **A tap opens Apple's picker at the moment of the notification**, not a draft: Lotti
   still gets only what the user picks ([ADR 0240](0240-an-event-of-a-picked-moment-waits-for-a-yes.md)).
   A reminder without a moment opens the picker as *Pick a moment* does.
4. **A draft that is open stays.** The tap then only brings Lotti to the front.
5. **Lotti sends no reminder of its own.** When and how often is the system's.

## Consequences

- The App IDs need the *Associated Domains* capability, and the provisioning profile has
  to be made after it was switched on, or a build cannot be signed.
- Without the file on the host, a tap opens the browser. Apple's servers fetch the file
  and can keep an old state of it for a day.
- With the events switched off a tap opens Lotti and nothing else.
