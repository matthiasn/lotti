---
type: Architecture
title: Backend services
description: What lives under services/ and tools/ for running beside the app, what the app talks to over the network, and where the hosted services are kept.
resource: ../../services
tags: [services, backend, matrix-provisioning, whisper, voxtral, ci]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-29T12:00:00Z }
stale_after: 2027-01-18
sources:
  - id: provider-config
    resource: ../../lib/features/ai/constants/provider_config.dart
    title: Default provider base URLs and names
    last_modified: 2026-09-19
  - id: python-services-release
    resource: ../../.github/workflows/python-services-release.yml
    title: Python services release
    last_modified: 2026-10-03
  - id: python-tools-ci
    resource: ../../.github/workflows/python-tools-ci.yml
    title: CI for the provisioning CLI and the shared Matrix package
    last_modified: 2026-10-03
  - id: provisioner-cli
    resource: ../../tools/matrix_provisioner
    title: Self-hosting provisioning CLI
    last_modified: 2026-12-17
  - id: subscription-client
    resource: ../../lib/features/sync/subscription
    title: The app's client for the hosted sync service
    last_modified: 2026-10-18
---

# What is here, and what is not

This repository holds the app and what a user runs **beside** it. The hosted
services an operator runs **for** users — paid sync provisioning with its
deploy stack, the AI proxy, the credits ledger and their dashboard — live in a
separate private repository, because they are how one operator runs paid
features rather than part of what people install.

| Group | Where | App depends on it | Built or tested in CI |
|-------|-------|-------------------|-----------------------|
| **Local inference servers** the user installs beside the app | `services/whisper_server`, `services/voxtral-local` | Yes, as optional providers at a default `localhost` URL | Released as binaries by `python-services-release.yml` on a version tag |
| **Self-hosting provisioning** for someone running their own homeserver | `tools/matrix_provisioner`, `services/shared/matrix` | Indirectly: the app redeems the bundles it prints | Tested by `python-tools-ci.yml` |
| **Account service** for the optional Lotti account | `account-service/` in `matthiasn/lotti-marketing` | Only over HTTP, in builds that set `LOTTI_ACCOUNT_API_URL` | In that repository |
| **Hosted services** of the paid offering | Private repository | Paid Lotti Sync only, over HTTP, in builds that set `LOTTI_SYNC_API_URL`; the AI proxy only if a user points a generic provider at it | In that repository |

`services/qwen/` is not a service: it is a README recipe for running a Qwen
model locally with `mlx_vlm`.

![What is here, and what is not](diagrams/backend-services-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["App"]}
  subgraph Device["User's device"]
    App["Lotti app"]
    Whisper["whisper_server<br/>localhost:8084"]
    Voxtral["voxtral-local<br/>localhost:11344"]
  end
  subgraph Self["Self-hosted homeserver"]
    CLI["tools/matrix_provisioner"]
    OwnSynapse["Synapse"]
  end
  subgraph Hosted["Hosted service (private repository)"]
    Prov["sync provisioning service"]
    Synapse["Synapse"]
  end
  App -->|OpenAI-compatible transcription| Whisper
  App -->|OpenAI-compatible transcription| Voxtral
  CLI -->|creates account and room| OwnSynapse
  CLI -.->|unsigned bundle, out of band| App
  App -->|entitlement, checkout, claim| Prov
  Prov -->|creates accounts| Synapse
  App -->|Matrix sync| OwnSynapse
  App -->|Matrix sync| Synapse
```

</details>

# Local inference servers

`whisper_server` and `voxtral-local` expose an OpenAI-compatible transcription
API on the user's machine. The app knows them only as provider types whose
default base URLs are `http://localhost:8084` and `http://localhost:11344`
(`ProviderConfig.defaultBaseUrls`); routing to them is described in
[AI provider routing](../features/ai/provider-routing.md), and how a desktop
node advertises them in [node profiles](../features/sync/node-profiles-and-auto-trigger.md).
Their release is part of the tag pipeline in
[Platform targets, CI and release](platform-and-release.md).

# Self-hosting provisioning

`tools/matrix_provisioner` creates a sync account and its encrypted room on
the user's own Synapse and prints the bundle a first device imports; its
provisioning flow and bundle codec are the `services/shared/matrix` package.
It issues unsigned (v2) bundles, which the app accepts for every homeserver
that is not the hosted service's — self-hosting needs nothing from the
operator. The user-facing walkthrough is the manual's *First device* page.

Its `purge_media.py` deletes the files every account on the homeserver (or
the ones named or matched) uploaded before the 30-day window. Every synced
entry is an uploaded file, and the room's retention policy only lets Synapse
purge events, so without `media_retention` in the homeserver
config, or this command where that config is out of reach, files accumulate
for good. Synapse's per-user bulk media delete takes no time filter, so the
command lists the user's files oldest first and deletes each one past the
cutoff by its ID.

# The hosted services, seen from the app

The app's only contract with the hosted side is the one it needs for paid
sync: the HTTP routes under `/api/v1/client/` that `lib/features/sync/subscription/`
calls (entitlement, checkout session, session status, claim, rotation
confirmation, portal link), and the bundle wire format — v2 unsigned, v3 with
an Ed25519 attestation the app verifies against `kLottiSyncBundleTrust`. Both
are described in the [sync overview](../features/sync/overview.md#paid-sync-web-checkout-and-signed-bundles).

The account service is a separate contract with a base URL of its own: five
routes under `/api/v1/account` that `lib/features/account/` calls, and, where it
offers AI, Mistral's API under `/api/v1/ai`, described in
[Account](../features/account.md). It knows nothing of sync or payment.

The AI proxy is not a dependency at all: the generic OpenAI-compatible
provider offers a default base URL of `http://localhost:8002/v1`, named
"AI Proxy (local)", and nothing else in the app is specific to it.

# Related

* [Platform targets, CI and release](platform-and-release.md) - the release
  pipeline that ships the local inference servers.
* [Security and privacy posture](security-and-privacy.md) - what leaves the
  device, and to which provider.
