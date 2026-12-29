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
- **Says what it is.** The account holds an email address and nothing they
  write. It includes no AI and no sync yet, and the screens say so.

It shows only in builds made with
`--dart-define=LOTTI_ACCOUNT_API_URL=https://…`, and never in a demo world. A
debug build also takes `http://localhost:<port>`, for a service on this machine.

## What it owns

The client for the account service, the sign-in in the OS keystore, the state of
signing in, and the Settings page.

It does not own the welcome, which shows it on its own stage: that is
[onboarding](../onboarding/README.md). The service itself lives in
`matthiasn/lotti-marketing`.

## Where the code lives

```text
lib/features/account/
├── api/     the HTTP client and what can go wrong
├── state/   keystore record, the sign-in, the steps to it
└── ui/      the shared field and behavior, the Settings page
```

## How it works

**→ [knowledge/features/account.md](../../../knowledge/features/account.md)**
