# Repository guidelines

## Deliver every completed change as a pull request

**Open a GitHub PR for every completed repository change, including docs and
tests. Only the user merges.** Never merge a PR, enable auto-merge, add it to
a merge queue, or push directly to the target branch.

1. Check the working tree and look for an open PR for this task. Continue on
   its branch if one exists. Otherwise use a dedicated branch from the intended
   base. Keep unrelated work out of the branch and leave local edits intact.
2. Run the checks that apply to the change, then review the diff. Commit only
   the task's files or hunks. Use Conventional Commits (e.g. `fix:`, `feat:`,
   `docs:`) with a concise, imperative subject. Keep secrets and local `.env`
   files out of Git.
3. Push the branch and open a PR ready for review, or update the existing PR
   for this task. **The user's request to make a change authorizes these
   commits, pushes and PR actions without further confirmation.** Respect
   explicit instructions to keep work local or stop earlier.
4. Explain the problem, solution and verification in the PR. Link relevant
   GitHub issues and include the required screenshot pairs for UI changes.
   Give reviewers all necessary context without relying on private trackers.
5. Return the PR link, checks run and any pending or failed checks. If
   publication is blocked, report the blocker and what remains unpublished.

## Start here

- Read [test/README.md](test/README.md) at the start of every session. Update
  it when you learn something relevant to testing.
- Before changing a subsystem, find its concept in the
  [knowledge index](knowledge/index.md). Verify it against the code and update
  it in the same change. For UI work, follow [UI changes](#ui-changes) **before
  editing**.
- Give a brief preamble before grouped tool calls. Keep a short plan in the
  planning tool for multi-step work. Prefer `rg` for searches and read at most
  250 lines per shell read.

## Development tools

- Use FVM for every Flutter command. The SDK is pinned in `.fvmrc`. See the
  [Makefile](Makefile) for targets such as `make deps` and `make integration_test`.
  Run locally with `fvm flutter run -d <device>`.
- Prefer MCP tools. Register the workspace URI with `dart-mcp.roots` (command
  `add`) first. Use `dart-mcp.pub` for packages and `dart-mcp.dart_fix` for fixes.
  If tests or fixes are unavailable, start the server with
  `fvm dart mcp-server --enable=run_tests,dart_fix`.
- For runtime inspection or hot reload, request the user's DTD URI and use
  `dart-mcp.dtd` to connect first.
- For current library docs, use `context7.resolve-library-id` followed by
  `context7.get-library-docs`.

## Dart and Flutter changes

- Follow [code style](knowledge/conventions/code-style.md) and
  [analysis_options.yaml](analysis_options.yaml). Use two spaces, `const` and
  `final` where possible, `lower_snake_case.dart` files, `PascalCase` types
  and `lowerCamelCase` members.
- Keep code modular and testable. Remove dead code, avoid duplication and
  review docstrings when changing functions. When feature versions coexist,
  keep new code independent of the old version.
- Never hand-edit generated files, including `*.g.dart` and `*.freezed.dart`.
  Regenerate with `make build_runner` or `make watch`. Follow the specific
  generators for localization and design tokens.
- Keep hand-written Dart files in `lib/` at or below 1,000 lines. Existing
  oversized files may only shrink. Lower or remove their entries in the
  [size baseline](test/architecture/file_size_baseline.json) when they do.
- Follow the [layer guard](tool/architecture/layer_guard.dart) (`make layer_check`).
  Import only from the same or lower layers. Foundation code cannot import
  features, and non-UI code cannot import another feature's UI. Keep the shell
  above features. The service locator is tracked separately by [tool/di](tool/di/).
  Move shared types down or invert dependencies. Never grow a baseline.

## Testing guidelines

Read the [testing conventions](knowledge/conventions/testing.md) before writing
tests. Use `flutter_test` and mirror source paths in `test/` with **one
`*_test.dart` file per source file**. Integration tests live in `integration_test/`.

- Reuse `test/mocks/mocks.dart`, `test/helpers/fallbacks.dart`,
  `setUpTestGetIt()`, `tearDownTestGetIt()` and `makeTestableWidget()`.
  Avoid per-file replacements. Clean up all shared state you change.
- Use deterministic dates and `fakeAsync` or `tester.pump(duration)`. Never
  use `Future.delayed`, `sleep()` or real timers in tests.
- Aim for full coverage of changed paths, including widgets. Assert observable
  behavior. A constructor call or `findsOneWidget` alone is insufficient.
- **Re-run every new regression test with the fix reverted.** Confirm it fails
  for the expected reason, restore the fix and confirm it passes. Resolve
  failures before adding more files. Never drop a test to get a green run.

### Verification before a PR

For documentation-only changes, check links and run applicable validators.
For Dart changes, follow these steps.

1. Run `fvm dart format .` before final checks. Do not use `dart-mcp.dart_format`.
   Review the formatter's diff for unrelated edits.
2. Run `dart-mcp.analyze_files` early and again after formatting. Use absolute
   paths in `roots[].paths`. Resolve every error, warning and info. Fix the
   root cause in production. Tests may use line-scoped ignores for clarity.
3. Use `dart-mcp.run_tests` **only for test files corresponding to touched
   files**. Run broader suites locally only when requested or when the change
   genuinely cannot be scoped. Leave the full suite to CI.
4. Before pushing an API or wiring change, run `fvm dart analyze --fatal-infos`
   with no path arguments, so callers in untouched files and `integration_test/`
   are checked, plus every `dart run tool/…` validator in
   [flutter-analyze.yml](.github/workflows/flutter-analyze.yml). Several are
   ratchets that only shrink. `make analyze` runs the analyzer alone.
5. Confirm changed code compiles and targeted tests pass before reporting
   success. PRs must pass the analyze workflow and the full test suite in CI.

## UI changes

Read the [design system](knowledge/features/design_system/) and
[screenshot conventions](knowledge/conventions/screenshots.md) first.

- **Capture `before/` from the base commit before editing UI code.** Use the
  [app-screenshots harness](.claude/skills/app-screenshots/SKILL.md) with
  fixtures from `test/test_data` and the penguin demo world only. Never use
  personal data or content from bug screenshots. The bucket and PR are public.
- **Design-system tokens are mandatory.** Use exported tokens or existing
  components for all visual values. Never hardcode spacing or font styles.
  Use `tokens.spacing.stepN`, component spacing or `tokens.typography.styles`.
  If nothing fits, ask before adding a token, alias, palette entry or
  hard-coded fallback.
- Verify a token in the selected Figma Desktop Bridge node's Inspect panel
  first, then in [tokens.json](assets/design_system/tokens.json), then in
  generated Dart. An empty Variables API response does not rule out a binding.
  Follow the [name mapping](knowledge/features/design_system/tokens-and-theming.md#one-token-three-names)
  and fix missing semantics at the source.
- **Keep displayed content visible and mounted during reloads**, even on
  failure. Replace it in place when fresh data arrives. Show a loading shell
  only on first load or a deliberate change of subject. Read async state
  with `.value`. Never read shown content through a bare `.when`, which runs
  `loading:` on every reload, or through `whenData` or `unwrapPrevious`, which
  drop the value. Key movable children and give builder lists a
  `findChildIndexCallback`. Test it as [stay while reload](knowledge/conventions/stay-while-reload.md)
  describes.
- Capture matching `after/` images for every surface and relevant variant.
  Inspect each pair, publish to R2 with `make pr_screenshots_publish` after
  committing the code and link the public URLs in the PR. Never commit
  screenshots to any repository.

## Localization

- Localize every user-visible label through `lib/l10n/*.arb`. Read the
  [localization conventions](knowledge/conventions/localization.md) and
  translate each label in every catalog. Add an `app_en_GB.arb` entry only
  when spelling differs from US English. Use informal language except in Romanian.
- Import `app_localizations_context.dart` and use `context.messages.labelName`.
  Run `make sort_arb_files` and `make l10n`. Check `missing_translations.txt`.
  Edit only the ARB sources.

## Documentation

Keep each fact in one place. Check the entire document you touch against the
code and correct outdated guidance.

- Feature READMEs in `lib/features/<x>/` describe behavior, ownership and code
  location in roughly 40–100 lines. End with a link to the knowledge concept.
- `knowledge/` describes runtime flows, invariants, key classes and pitfalls.
  Follow the [OKF v0.2 frontmatter rules](knowledge/conventions/knowledge-bundle.md).
  Never set `verified` on your own concept. Check that referenced paths exist.
  Use Mermaid for flows and include a diagram for every implemented lifecycle
  or state machine. Prefer `stateDiagram-v2` and include only real states.
- For [drawn diagrams](knowledge/conventions/knowledge-bundle.md#drawn-diagrams)
  in `knowledge/` and `docs/architecture/`, edit the folded Mermaid source and
  run `make diagrams` to regenerate the SVG. Never edit a drawing by hand.
- Run `make knowledge_check` after any change under `knowledge/` or to these
  diagrams. It validates concepts, Mermaid syntax and generated drawings.
- [ADRs](docs/adr/) record decisions at a point in time. Cite them from
  concepts and leave existing decisions intact.

## Release notes

- For user-visible changes, add one `changelog.d/YYYY-MM-DD-slug.md` per PR.
  Follow the [fragment format](changelog.d/README.md) and run `make changelog_check`.
  Skip docs, tests, internal changes and fixes for bugs that never shipped.
- Only the [release workflow](.agents/skills/release/SKILL.md) may edit
  `CHANGELOG.md`, `flatpak/com.matthiasn.lotti.metainfo.xml` or the `version:`
  line in `pubspec.yaml`.

## Issue tracking

- Use [GitHub Issues](https://github.com/matthiasn/lotti/issues) for public
  bugs, feature requests and contributor coordination.
- Authorized maintainers may use [Beads](.agents/skills/beads/SKILL.md) for
  private plans, dependencies and handoffs. Public contributors need no access.
  **Beads sync requires separate explicit user or orchestrator authorization.**
  Never store secrets in Beads or install repository-controlled hooks for it.
