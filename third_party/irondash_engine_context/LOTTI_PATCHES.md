# Lotti fork of `irondash_engine_context`

Vendored copy of [`irondash_engine_context`](https://pub.dev/packages/irondash_engine_context) **0.5.5**, wired in through a `path` `dependency_override` in the repo root `pubspec.yaml`.

## Why we fork

Flutter 3.50 requires Gradle 9, which removed `Project.exec`. The bundled Cargokit Gradle plugin (`cargokit/gradle/plugin.gradle`) still calls it, so every Android build fails with `Could not find method exec()`. Upstream has no release with the fix.

## The patch

`CargoKitBuildTask` becomes abstract, injects `ExecOperations` and calls `execOperations.exec { ... }` instead of `project.exec { ... }` (the same change `flutter_vodozemac` 0.9.2 ships in its Cargokit).

## Dropping the fork

Delete this directory and its `dependency_overrides` entry once upstream releases a `irondash_engine_context` whose `cargokit/gradle/plugin.gradle` uses `ExecOperations`.
