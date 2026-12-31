# Architecture

Cross-cutting runtime structure — the parts no single feature owns.

* [System overview](overview.md) - what Lotti is, how the codebase is layered, and which concept to read next.
* [Bootstrap and dependency injection](bootstrap-and-di.md) - how the app starts, which singletons GetIt owns, and why registration order is load-bearing.
* [Profiles and demo mode](profiles-and-demo-mode.md) - how guest worlds are isolated from the real one: registry, path scoping, capability-gated sync, and the in-app switch.
* [Persistence layer](persistence.md) - the Drift/SQLite databases, how connections are opened and migrated, and how writes reach the UI.
* [Navigation and app shell](navigation.md) - independent Beamer stacks behind one IndexedStack, and the rules that decide which chrome each route gets.
* [Security and privacy posture](security-and-privacy.md) - what is encrypted, what is not, where secrets live, and what leaves the device.
* [Device location](device-location.md) - how a new entry gets its geolocation: platform routing, the native sources without Google Play Services, permission, timeouts and the IP fallback, and how its place is named without a network.
* [Logging and diagnostics](logging-and-diagnostics.md) - the opt-in logging domains, where their lines land, and why errors bypass the gate.
* [Signals](signals.md) - the journal series goals and habits both evaluate, bucketed by calendar day, and the habit rule evaluator.
* [Success semantics](success-semantics.md) - the deterministic goal and habit verdicts as definitions, the theorems they satisfy, and the checks that prove each.
* [Day indicators](day-indicators.md) - the shared day-mark model and the cells, strip, track geometry and legend goals and habits draw their per-day squares with.
* [Shared widgets](shared-widgets.md) - the widgets that belong to no single feature.
* [Backend services](backend-services.md) - what lives under services/: the local inference servers the app can use, the sync provisioning stack, and the billing proof of concept reachable only as an optional generic provider.
* [Platform targets, CI and release](platform-and-release.md) - every platform target from one codebase, the checks each branch runs, and the tag that triggers the release pipelines.

# Related

* [Domain concepts](../domain/) - the entities these layers move around.
* [Feature concepts](../features/) - per-module runtime detail.
