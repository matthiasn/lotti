# Lotti fork of `super_native_extensions`

Vendored copy of [`super_native_extensions`](https://pub.dev/packages/super_native_extensions) **0.9.1**, wired in through a `path` `dependency_override` in the repo root `pubspec.yaml`.

## Why we fork

Flutter 3.50 requires Gradle 9, which removed `Project.exec`. The bundled Cargokit Gradle plugin (`cargokit/gradle/plugin.gradle`) still calls it, so every Android build fails with `Could not find method exec()`. Upstream has no release with the fix.

## The patch

`CargoKitBuildTask` becomes abstract, injects `ExecOperations` and calls `execOperations.exec { ... }` instead of `project.exec { ... }` (the same change `flutter_vodozemac` 0.9.2 ships in its Cargokit).

## Dropping the fork

Delete this directory and its `dependency_overrides` entry once upstream releases a `super_native_extensions` whose `cargokit/gradle/plugin.gradle` uses `ExecOperations`.
