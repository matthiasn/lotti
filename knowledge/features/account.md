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

An account is an id and an email address. With AI the service also counts what
was used this month, and keeps that until the month ends even when the account is
deleted (`accountDeleteWarning`). It is optional: everything the app
does without one it goes on doing. It can bring AI ([below](#the-ai-it-brings));
it carries no sync and no payment yet, and never holds any content or
encryption key.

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
| Sign out | Gone here at once, and the AI's credential with it, then the service is told. Works offline |
| Delete account | Only once the service confirms. A 401 drops the sign-in. It can mean that an earlier try did delete the account and only its answer was lost, so the user is told it may be gone, and never to sign in again: that would make it anew |

A late answer never touches a newer sign-in: `_forget` drops a session only
while it is still the current one. A sign-in made while the old one is being
dropped is stored only after that, or the removal would take it too.

# The AI it brings

A service may offer AI. `GET /api/v1/ai/usage` tells: a 404 means it has none,
otherwise it answers how much of the month is used and when the next one
starts. `AccountAiController` asks once someone is signed in, and sets the
app's AI up to match before it has a value. The app's root listens to it from the
start, so it does not matter which screen the sign-in ended on, and a set-up that
failed is tried again on the next start. Settings → Account says why it failed
and offers to try again sooner.

![The AI it brings](diagrams/account-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["on"]}
    [*] --> off
    off --> on: signed in · the service has AI
    on --> on: opened again · usage read anew
    on --> off: signed out · sign-in refused · account deleted
    on --> off: the service has no AI any more
```

</details>

- **On** is an ordinary provider of the type `InferenceProviderType.lotti`,
  with its models and its profile (`LottiAiConnection`). It speaks Mistral's
  API at `<service>/api/v1/ai`, so everything that works with a Mistral key
  works with it ([provider routing](ai/provider-routing.md#the-lotti-account)).
- **Off** takes the credential away and leaves the rows. They sync, and another
  device may still be signed in. A provider without a credential is not usable,
  and AI settings do not list it.
- **The credential is the session token, and it never leaves the device.**
  `withoutDeviceCredential` takes it off every message that carries the
  provider, and `withKeptApiKey` ignores one that arrives.
- **It becomes the default profile only when none is chosen**, as it is turned
  on, and stops being it when it is turned off, so that a key connected later
  can take its place. An own key set up before keeps doing what it does: where a
  recording names no model, one of the user's own that has its key hears it
  before the account's.
- **No answer changes nothing**: offline, what was set up stays set up.

The service gives each account a share per month. Settings → Account shows how
much is used and when it starts again. A request past it is refused with
`ai_limit_reached`, which reaches the user as a sentence of its own rather than
as a provider's error (`LottiAiRefusal`), while dictating too.

**The screens say where requests go**: through Lotti's server to Mistral
(`accountAiNote`), both when the AI is offered and where its use is shown.

# The service

`AccountApi` calls five routes under `/api/v1/account` and one under
`/api/v1/ai`. It follows no
redirects, so a code or token goes nowhere but the configured host. Every
failure becomes an `AccountFailure`, and `accountFailureMessage` gives each its
own words. The service is `account-service/` in `matthiasn/lotti-marketing`
([backend services](../architecture/backend-services.md)).
