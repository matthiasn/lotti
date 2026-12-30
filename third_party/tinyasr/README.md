# tinyasr (vendored)

On-device speech recognition from <https://github.com/dkaraush/tinyasr>,
Apache-2.0, at commit `c2e03f26442ab2e4b9e14c3919a85eede2f86d84`.

- `rust/`: the upstream crate, unmodified: `src/`, `include/`, `Cargo.toml`,
  `LICENSE` and `README.md`. `Cargo.lock` is ours; the crate has no
  dependencies. Models, web demo and benchmarks are left out.
- `hook/build.dart`: compiles the crate into a dynamic library for the target
  being built. It needs a Rust toolchain. Without one, debug builds and tests
  go on without the engine, and release builds fail.
- `lib/tinyasr.dart`: the Dart bindings.

It is vendored because the crates.io release (0.1.0) predates both the Apache
licence and the current API.

To update, replace the files in `rust/` with those of the new commit, change
the commit above, and check `rust/include/tinyasr.h` for API changes. A new
engine version may need newer model files: see
`lib/features/ai/speech/tiny_asr_model.dart`.
