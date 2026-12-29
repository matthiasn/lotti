# Account

The optional Lotti account: an email address, and a code instead of a password.

## What it does for the user

- **Signs up and signs in the same way.** They enter their address, then the
  eight-digit code sent to it; the last digit signs them in. There is no
  password to choose or forget.
- **Is offered, never required.** The welcome leads with it and has their own
  key and the sample data beside it. Without an account the app does all it did
  before.
- **Can be left at any time.** Settings → Account signs this device out, or
  deletes the account after asking. What they wrote stays on their devices
  either way.
- **Brings AI, where the service offers it.** Signing in sets it up: no key to
  find or paste. Settings → Account shows how much of the month is used and
  when it starts again. An own key works beside it as before.
- **Says what it is.** The account holds an email address and nothing they
  write. The screens say that AI requests go through Lotti's server to Mistral.
  It includes no sync yet.

It shows only in builds made with
`--dart-define=LOTTI_ACCOUNT_API_URL=https://…`, and never in a demo world. A
debug build also takes `http://localhost:<port>`, for a service on this machine.

## What it owns

The client for the account service, the sign-in in the OS keystore, the state of
signing in, whether the account's AI is on, and the Settings page.

How that AI is set up and called belongs to [AI](../ai/README.md).

It does not own the welcome, which shows it on its own stage: that is
[onboarding](../onboarding/README.md). The service itself lives in
`matthiasn/lotti-marketing`.

## Where the code lives

```text
lib/features/account/
├── api/     the HTTP client and what can go wrong
├── state/   keystore record, the sign-in, the steps to it, the account's AI
└── ui/      the shared field and behavior, the Settings page
```

## How it works

**→ [knowledge/features/account.md](../../../knowledge/features/account.md)**
