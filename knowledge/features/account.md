---
type: Feature Module
title: Account
description: The optional Lotti account — an email address and a one-time code, a sign-in kept in the OS keystore, and a build define that decides whether it exists at all.
resource: ../../lib/features/account
tags: [account, sign-in, keystore, onboarding, settings]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-29T12:00:00Z }
stale_after: 2027-04-29
sources:
  - id: src
    resource: ../../lib/features/account
    title: Account feature source
    last_modified: 2026-12-29
  - id: secure-storage
    resource: ../../lib/services/secure_storage.dart
    title: SecureStorage — the keystore the sign-in lives in
---

An account is an id and an email address. It is optional: everything the app
does without one it goes on doing. It carries no sync, no AI and no payment
yet, and never any content or encryption key.

# Whether it exists

`accountBaseUrlProvider` reads `--dart-define=LOTTI_ACCOUNT_API_URL=…`. Only an
`https://` address counts, or in a debug build `http://` to `localhost` or
`127.0.0.1`, for a service on the same machine. Without one, `accountAvailableProvider` is false and
nothing of the feature shows: no button on the welcome, no row in Settings, and
no request is ever made.

**A demo world never offers it.** The keystore is shared between worlds, so
signing out or deleting in the demo would reach the user's real account.

# Signing in

![Signing in](diagrams/account-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["done"]}
    [*] --> email
    email --> code: a code was asked for
    code --> code: another code · a wrong code
    code --> email: change the address
    code --> done: the right code
    done --> [*]
```

</details>

`AccountSignInController` holds these stages (`AccountSignInStage`), whether a
try is running, and why the last one failed. Sign-up and sign-in are the same
two calls: the service makes the account with the first right code.

Two places show it, the welcome ([onboarding](onboarding.md)) and Settings →
Account. Both build on `AccountSignInBuilder`, which owns the typed text and
what each button does, so they differ in layout only.

**Each request for a code has its own challenge**, a random id the service
answers with. A code works only with the challenge of its request, which ties it
to this device and keeps a stranger's guesses away from it. The state keeps the
newest one, so after asking again only the newest code works; a request that
fails leaves the last one usable.

**A whole code goes off by itself**, each only once. An iPhone's number pad has
no return key and lies over the welcome's button. A refused code or address gets
the cursor back; after any other failure the keyboard goes, so the button to try
again is in reach.

**A sent code is no promise of mail.** The service answers the same for an
address that may not sign up, so nobody can find out who is invited. The code
stage therefore says that sign-up is by invitation. That sentence
(`accountCodeNote`) has to go when sign-up opens to everyone. Asking again is
confirmed in the same careful words (`accountCodeResent`).

**Closing the screen does not lose a sign-in on its way.** The session is
stored by `AccountController`, which outlives the screen.

# The sign-in

`AccountController` is the one owner of the `AccountSession` (token and
account). `AccountStore` keeps it in the keystore under
`LOTTI_ACCOUNT_SESSION`; it never reaches a database, a backup or the sync, so
each device signs in for itself.

| Action | What happens |
|---|---|
| Sign in | Stored first, then shown. A keystore that refuses it ends the session again (`notStored`) |
| Open Settings → Account | `verify()` asks whether it still stands. Only a 401 drops it; no answer changes nothing |
| Sign out | Gone here at once, then the service is told. Works offline |
| Delete account | Only once the service confirms. A 401 drops the sign-in. It can mean that an earlier try did delete the account and only its answer was lost, so the user is told it may be gone, and never to sign in again: that would make it anew |

A late answer never touches a newer sign-in: `_forget` drops a session only
while it is still the current one.

# The service

`AccountApi` calls five routes under `/api/v1/account`. It follows no
redirects, so a code or token goes nowhere but the configured host. Every
failure becomes an `AccountFailure`, and `accountFailureMessage` gives each its
own words. The service is `account-service/` in `matthiasn/lotti-marketing`
([backend services](../architecture/backend-services.md)).
