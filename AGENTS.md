# Repository Guidelines

## Project Structure & Module Organization
- `lib/` — Flutter/Dart source (features, services, widgets). Do not edit generated files (`*.g.dart`, `*.freezed.dart`).
- `test/` and `integration_test/` — unit and integration tests; keep test files as `*_test.dart`.
- `assets/` — images, icons, and other static assets.
- Platform targets: `android/`, `ios/`, `macos/`, `linux/`, `windows/`.
- Tooling & CI: `Makefile`, `.buildkite/`, `analysis_options.yaml`, `l10n.yaml`.
- Localization: `lib/l10n/*.arb` with `missing_translations.txt` for gaps.

## Build, Test, and Development Commands
- Install deps: `make deps` (runs through FVM when `fvm` is installed).
- Static analysis: `make analyze` (Very Good Analysis rules).
- Unit tests + coverage: `make test` • HTML report: `make coverage`.
- Code generation: `make build_runner` • Watch mode: `make watch`.
- Localization generation: `make l10n` (prints missing translations) • Sort ARB: `make sort_arb_files`.
- Run locally: `fvm flutter run -d macos` (or `flutter run -d <device>`).
- Integration tests: `make integration_test`.
- Packaging (examples): `make ios`, `make macos`, or `make bundle` (see Makefile for more).

## Coding Style & Naming Conventions
- Follow `analysis_options.yaml` (Very Good Analysis). 2‑space indent, prefer `const` and `final`.
- Files: `lower_snake_case.dart`; types (classes/enums): `PascalCase`; members: `lowerCamelCase`.
- Keep hand-written files in `lib/` at or below 1,000 lines. `test/architecture/file_size_ratchet_test.dart` fails on a new file above that, and holds the files already above it at their current size (`file_size_baseline.json`): put new code in a file of its own, and lower or delete an entry when a file shrinks.
- Imports in `lib/` follow the layer order in `tool/architecture/layer_guard.dart` (`make layer_check`): no feature imports one ranked above it, `lib/classes`, `database`, `services`, `logic` and `utils` import no feature, non-UI code never imports another feature's UI, and nothing below the shell imports it (the service locator excepted, which `tool/di` counts). Existing breaks are baselined and may only shrink — move the shared type down or invert the dependency rather than adding one.
- Format before committing: `fvm dart format .`.
- Do not modify generated code (`*.g.dart`, `*.freezed.dart`); regenerate via `make build_runner`.

## Testing Guidelines
- Framework: `flutter_test`, helpers in `test/`. Name tests `*_test.dart` and co-locate by feature. **One test file per source file**, mirroring the path.
- Run tests via the dart-mcp server, **only for the files you actually touched**. Do not run the whole suite locally, and do not run a whole feature's suite either — `agents` alone takes minutes, worse in a Linux VM. CI runs everything ten-way sharded on every push, so let it. Broader local runs only when asked, or when a change genuinely cannot be scoped to the files you touched.
- **Never `Future.delayed`, `sleep()` or a real `Timer` in a test.** Use `fakeAsync` or `tester.pump(duration)`, and deterministic dates rather than `DateTime.now()`.
- **Reuse the shared harness**: mocks from `test/mocks/mocks.dart`, fallbacks from `test/helpers/fallbacks.dart`, `setUpTestGetIt()` / `tearDownTestGetIt()`, `makeTestableWidget()`. Never improvise a per-file equivalent.
- **Every test must assert something meaningful.** `findsOneWidget` alone proves only that the tree built; a constructor smoke test proves nothing at all.
- **Re-run every new regression test with the fix reverted.** If it still passes, it is not testing the fix.
- The full contract — the DRY rules, the infrastructure table, the quality bar, the vacuous-pass traps, property tests, time-driven UI — is [knowledge/conventions/testing.md](knowledge/conventions/testing.md), plus [test/README.md](test/README.md) for the fake-time policy and mocktail hygiene. Read them rather than working from this summary.

## Commit & Pull Request Guidelines
- Use Conventional Commits (e.g., `feat:`, `fix:`, `chore:`, `ci:`). Keep subjects concise and imperative.
- PRs must pass `make analyze` and `make test`; include a clear description and linked issues.
- **UI changes need a before/after screenshot pair per surface**, captured with the harness (see the `app-screenshots` skill). Capture `before/` from the base commit *first* — it cannot be reconstructed once the change is in. **Fixtures come from `test/test_data` and the penguin demo world only — never from a user's own habits, tasks, notes or bug screenshots**; a capture is published to a public bucket and a public PR. **Never commit screenshots to any repo.** Publish the pair to the R2 bucket with `make pr_screenshots_publish` and link the printed public URLs from the PR body. The staging layout, the naming rules and the publish command are in [knowledge/conventions/screenshots.md](knowledge/conventions/screenshots.md).
- Update docs and localization as needed (run `make l10n`).

## Security & Configuration Tips
- Never commit secrets. Use `.env` for local config; keep it out of VCS.
- Use FVM (`.fvmrc`) to match the repo’s Flutter version: `fvm flutter ...`.

## Agent MCP Usage
- Prefer MCP tools over raw shell commands:
  - Use `dart-mcp` for analyzer, tests, formatting, fixes, pub, and build tasks.
    - Analyze: `dart-mcp.analyze_files`
    - Tests: `dart-mcp.run_tests` (set platforms as needed)
    - Format: `fvm dart format .`
    - Apply fixes: `dart-mcp.dart_fix`
    - Pub: `dart-mcp.pub` (e.g., `get`, `add`, `upgrade`)
    - Hot reload/runtime hooks: connect to the Dart Tooling Daemon first
  - Use `context7` for up-to-date docs. Resolve with `context7.resolve-library-id`, then fetch via `context7.get-library-docs`.
- Register the repo root before using `dart-mcp` commands: `dart-mcp.add_roots` with the workspace URI.
- For runtime/Flutter app introspection, request a DTD URI from the user and connect via `dart-mcp.connect_dart_tooling_daemon`.
- Follow the planning and preamble conventions:
  - Send a brief preamble before grouped tool calls.
  - Keep a concise plan in your agent's planning tool for multi-step work.
- Test-first workflow when adding/fixing tests:
  - Run `dart-mcp.analyze_files` to catch lints quickly.
  - Run `fvm dart format .` to normalize diffs. Do not use `dart-mcp.dart_format`.
  - Run targeted tests (single file or folder) via `dart-mcp.run_tests` before broad runs.
  - Iterate until the targeted tests pass; CI runs the full suite.
- Do not edit generated files (`*.g.dart`, `*.freezed.dart`); run `dart-mcp.pub` + `make build_runner` (or `dart run build_runner`) via MCP when regeneration is required.
- Favor `rg` for searches and read files in chunks (≤250 lines) when using shell reads.

## Analyzer Zero‑Warning Policy
- Before opening a PR, the analyzer must report zero warnings or infos.
- Always run `dart-mcp.analyze_files` and address every message:
  - In tests, you may add line ignores for clarity (e.g., `// ignore: avoid_redundant_argument_values`).
  - In production code, fix the root cause rather than ignoring.
- Run `fvm dart format .` to normalize formatting prior to final checks. Do not use
  `dart-mcp.dart_format`.

## Documentation

Documentation is split by audience. **No fact is written twice.**

- **`lib/features/<x>/README.md` — product description.** What the feature does,
  what it owns versus what it delegates, and where the code sits. Roughly 40–100
  lines, ending with a link to its knowledge concept. If a README starts
  explaining provider routing or wake scheduling, that content belongs in
  `knowledge/`.
- **`knowledge/` — the architecture, in OKF v0.2 form.** Runtime flows, state
  machines, invariants, key classes, gotchas. This is the durable, agent-readable
  map of how the app actually works. Read the relevant concept *before* changing
  a subsystem, and update it in the same change.
  [knowledge/index.md](knowledge/index.md) is the entry point: it carries the
  reading order and the code-to-concept map.
- **`docs/adr/` — decisions.** An ADR records a choice at a point in time and is
  not rewritten; concepts cite ADRs rather than restating them.

**These concepts are derived maps, not authority.** The source code outranks
them: if a concept contradicts the code, the concept is the defect, and fixing it
is part of your change. Verify a claim before you depend on it.

Rules for `knowledge/`:

- Every concept carries required OKF frontmatter, and `make okf_check` fails on a
  missing or malformed field. The field-by-field contract is in
  [knowledge/conventions/knowledge-bundle.md](knowledge/conventions/knowledge-bundle.md)
  — follow it there rather than from memory.
- Do **not** set `verified` on a concept you wrote. That field records
  independent confirmation by someone other than the author.
- Use Mermaid diagrams generously for flows, architecture, data movement and
  lifecycles. If the code contains a real lifecycle or state machine, the
  concept must include a diagram for it — prefer `stateDiagram-v2`, and never
  invent states that are not implemented.
- Every path a concept references must exist. `make okf_check` fails the build
  on a dangling code pointer, which is the mechanism that keeps the map honest.
- Run `make knowledge_check` after touching anything under `knowledge/`. It runs the Dart validator *and* parses every Mermaid diagram — `make okf_check` alone cannot see a diagram that fails to render.
- Diagrams under `knowledge/` and `docs/architecture/` are drawn: each Mermaid block sits folded under an SVG in the [diagram-design](https://github.com/cathrynlavery/diagram-design) style. Edit the Mermaid, then run `make diagrams` — `make knowledge_check` fails while a drawing is older than its block. Never edit a drawing by hand. How hints such as the focal node work is in [knowledge/conventions/knowledge-bundle.md](knowledge/conventions/knowledge-bundle.md#drawn-diagrams).

## Misc
- Whenever touching any function, consider its docstring and if it needs updating
- Only report completion after code compiles and all tests pass; verify via analyze and test via the dart-mcp server.
- Invest in making tests work; avoid deleting or abandoning failing tests prematurely.
- When old and new feature versions coexist, create no dependencies from the new code to the old — the old code is meant to be removed once the new one reaches parity.
- Uphold high standards: DRY where sensible, proper modularity, and strong testability.
- Use `fvm` for all `flutter` commands.

## Localization (l10n)
- All user-visible label texts MUST be localized using arb files in `lib/l10n/`.
- Never hardcode strings that users will see — add them to the arb files instead.
- **Add every new label to every catalog in `lib/l10n/`**, translated — not a
  subset. The catalog list, the `app_en_GB.arb` exception and the per-language
  register table live in
  [knowledge/conventions/localization.md](knowledge/conventions/localization.md).
  Read it rather than working from a count or a list quoted anywhere else,
  including here.
- Access localized strings via `context.messages.labelName` (import `app_localizations_context.dart`).
- After adding labels, run `make l10n` to generate the Dart files.
- Run `make sort_arb_files` to keep arb files consistently sorted.
- Edit the `.arb` sources and regenerate; `lib/l10n/app_localizations_*.dart` is generated output.
- **Use the informal register** in every translation, with Romanian as the one deliberate exception. Which pronouns that means per language is in the concept linked above.

## Implementation discipline

Every UI change is bound by the design system. Read
[knowledge/features/design_system/](knowledge/features/design_system/) before
touching visual code — the token pipeline and its naming, the component contracts,
and what is enforced at construction rather than by review.

- **Design-system tokens are mandatory.** For colors, spacing, radii, typography, elevation, and other visual styling values, always use the exported design-system tokens or existing design-system abstractions first.
- **Spacings and font styles MUST come from the Design System.** Never hardcode spacing values (raw numbers in `EdgeInsets`/`SizedBox`/local `const double` constants) or font styles (raw `fontSize`/`fontWeight`/`TextStyle` constructors). Use `tokens.spacing.stepN` (or `cardPadding`/`cardItemSpacing`/`sectionGap`) and `tokens.typography.styles.{display,heading,subtitle,body,others}.<name>`. If no suitable token exists, stop and ask before introducing one.
- **Do not invent ad hoc visual values by default.** Before adding a hard-coded color, spacing value, radius, opacity, or a one-off semantic alias for a visual token, first check the design-system token export and existing design-system components/palettes.
- **Ask before introducing new visual tokens or hard-coded values.** If no suitable design-system token exists, stop and ask for permission before creating an ad hoc fallback, local palette entry, or other non-token visual value.
- **Never use loading states over content: stay while reload. This is a hard rule.** Once a surface has shown its content, a reload — sync, a database notification, an agent wake, a transcript landing, any watched dependency — must not take it off the screen: no spinner, skeleton, empty placeholder or error shell in its place, and no teardown and rebuild of the same content. Keep the shown data until the new data replaces it in place. A loading shell is allowed only on the first load and on a deliberate change of subject (another day, person or route); progress for a background reload is a quiet local affordance at most.
  - Read async state with `.value` and show a shell only while it is null. A bare `.when` runs `loading:` on every reload (Riverpod 3 defaults `skipLoadingOnReload` to false); `whenData` and `unwrapPrevious` drop the value.
  - Key every list child whose position can shift, and give every `*.builder` list a `findChildIndexCallback` — without it a builder list matches by index even when its children carry keys, and rebuilds everything below an insertion.
  - The rationale, the before/after code and how to test it: [stay while reload](knowledge/conventions/stay-while-reload.md).
- **Prefer fixing the token source over patching the widget.** If a Figma export flattened or obscured a semantic token name, prefer tracing it back to the exported token set or improving the import/export path instead of hard-coding a widget-level substitute.
- **Check the token name in the actual Figma node inspect panel first.** Even when the Variables API is incomplete or unavailable, the selected node often shows the bound token name directly under Colors, e.g. `background/02`.
- **Know the naming path across tools.** The same token is named differently in Figma, `tokens.json` and Dart — the table is in [design tokens and theming](knowledge/features/design_system/tokens-and-theming.md#one-token-three-names). Treat them as one token with normalised naming, not as different concepts.
- **Verifying a visual token, in order:** inspect the selected node in Figma Desktop Bridge, confirm the entry in `assets/design_system/tokens.json`, then map it to the generated token. If the inspect panel already shows the name, do not conclude it is unavailable just because the Variables API returned empty data.
- Always ensure the analyzer has no complaints and everything compiles. Also run the formatter
  frequently.
- Prefer running commands via the dart-mcp server.
- Only move on to adding new files when already created tests are all green.
- Aim for full coverage of every code path.
- Every widget we touch should get as close to full test coverage as is reasonable, with meaningful
  tests.
- **Release notes go in `changelog.d/`, never straight into `CHANGELOG.md`.** Add one new file
  per pull request — `changelog.d/YYYY-MM-DD-slug.md`, holding the `### Fixed` (or `### Added`,
  `### Changed`, …) section your change deserves, worded as it should read to a user. **Never
  edit `CHANGELOG.md`, `flatpak/com.matthiasn.lotti.metainfo.xml` or the `version:` line in
  `pubspec.yaml`.** Those three are written at the top by everything, so they are written once
  per release, by the release — which is what stops concurrent pull requests conflicting over
  prose they do not share. The format, the naming and what deserves an entry at all are in
  [changelog.d/README.md](changelog.d/README.md); `make changelog_check` validates it.
- Fragments are only for what a user would actually notice — not dependency bumps, refactors,
  test-only changes, CI tweaks, docs, or a bug introduced and fixed before it ever shipped. If
  in doubt, ask, but default to no fragment when nothing changes at runtime.
- Assembling a release — fragments into `CHANGELOG.md` and the Flathub metainfo, version bump,
  tag — is [.agents/skills/release/SKILL.md](.agents/skills/release/SKILL.md). It is the only
  change permitted to touch those three files.
- Update the documentation we touch such that it matches reality in the codebase, not only
  for what we touch but in its entirety. See "Documentation" above for which file gets what.
- Use fvm when running any flutter command
- Read test/README.md on every session start and keep it up to date when gaining relevant new information
- Do not hoard code. We do not keep unused code around. Also, this is no library, there are no known mysterious callers for whom we would keep any code around.

## Issue Tracking

- Public bugs, feature requests, and contributor coordination belong in
  [GitHub Issues](https://github.com/matthiasn/lotti/issues).
- Authorized maintainers may use the private Beads tracker for implementation
  plans, dependencies, handoffs, and durable agent memory. Follow
  `.agents/skills/beads/SKILL.md`.
- Public contributors are not expected to install Beads or have access to the
  private tracker. PR descriptions and GitHub issue links must contain all
  context needed for public review.
- Agent-local planning tools remain appropriate for the current turn. Beads is
  the durable maintainer record, not a replacement for a short execution plan.
- Beads sync, Git commits, and pushes require explicit user or orchestrator
  authority. Never store secrets in Beads.
- Do not install repository-controlled Git, Codex, or Claude hooks for Beads.
  Maintainers run `bd prime`, `bd dolt pull`, and `bd dolt push` explicitly.
