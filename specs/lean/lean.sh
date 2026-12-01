#!/usr/bin/env bash
# Build the Lean proofs in this directory; any error, warning or sorry fails.
#
#   specs/lean/lean.sh
#
# Uses `lake` from PATH when there is one (elan reads lean-toolchain).
# Otherwise the pinned Linux release is downloaded once, checksum-verified,
# and cached in LEAN_TOOLS_DIR (default: ~/.cache/lotti-lean). On macOS,
# install elan.
set -euo pipefail

LEAN_VERSION="4.36.0"
LEAN_SHA256="2b7ab1ed8b92d2e6abfaf41344823b510064dbc9c0260cac73eb496ab2dea6eb"

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$(cat "$here/lean-toolchain")" != "leanprover/lean4:v$LEAN_VERSION" ]]; then
  echo "lean-toolchain and LEAN_VERSION in lean.sh disagree; bump both" >&2
  exit 1
fi

# Any `lake` on PATH is used only when it builds with the pinned release:
# elan's proxy selects it from lean-toolchain, a standalone install may not.
if command -v lean >/dev/null && command -v lake >/dev/null &&
  [[ "$(cd "$here" && lean --version)" == *"version $LEAN_VERSION,"* ]]; then
  :
else
  tools_dir="${LEAN_TOOLS_DIR:-$HOME/.cache/lotti-lean}"
  home="$tools_dir/lean-$LEAN_VERSION-linux"
  if [[ ! -x "$home/bin/lake" ]]; then
    mkdir -p "$tools_dir"
    archive="$tools_dir/lean-$LEAN_VERSION-linux.tar.zst"
    curl -fsSL -o "$archive.part" \
      "https://github.com/leanprover/lean4/releases/download/v$LEAN_VERSION/lean-$LEAN_VERSION-linux.tar.zst"
    # Verify before unpacking: a bad download must not poison later runs.
    digest="$(sha256sum "$archive.part")"
    if [[ "${digest%% *}" != "$LEAN_SHA256" ]]; then
      rm -f "$archive.part"
      echo "Lean release checksum mismatch" >&2
      exit 1
    fi
    tar --zstd -xf "$archive.part" -C "$tools_dir"
    rm -f "$archive.part"
  fi
  PATH="$home/bin:$PATH"
fi

cd "$here"
lake build
