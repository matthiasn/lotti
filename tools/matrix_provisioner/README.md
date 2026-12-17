# Matrix Provisioner

Admin CLI tool that creates a Matrix user account and sync room on a Synapse
homeserver, then outputs a Base64url-encoded (no padding) provisioning bundle
for import into the Lotti desktop client.

> **The provisioning flow lives in `services/shared/matrix`.** This module is the
> command-line front end — argument parsing, credential resolution, stderr
> progress and file output. `provision.py` adds `services/` to `sys.path` at
> import time so it still runs standalone from its own virtualenv.
>
> **This is the self-hosting path.** It talks to your Synapse directly, writes
> the bundle to a file and keeps no record. The bundles it creates are unsigned,
> which the app accepts for any homeserver that is not the hosted Lotti Sync
> service.

## Prerequisites

- Python 3.10+
- A Synapse homeserver with admin API access
- An admin account on the homeserver

## Setup

```bash
cd tools/matrix_provisioner
make setup-env
source .venv/bin/activate
make install-dev
```

## Usage

```bash
# Recommended: password via env var (avoids shell history exposure)
export MATRIX_ADMIN_PASSWORD='<secret>'
python provision.py \
  --homeserver https://matrix.example.com \
  --admin-user admin \
  --username lotti_sync_user42 \
  --output-file bundle.txt

# Alternative: interactive prompt (no shell history exposure)
python provision.py \
  --homeserver https://matrix.example.com \
  --admin-user admin \
  --username lotti_sync_user42 \
  --output-file bundle.txt
# → prompts: "Admin password: "

# Least secure: password via CLI flag (visible in shell history/ps)
python provision.py \
  --homeserver https://matrix.example.com \
  --admin-user admin \
  --admin-password <secret> \
  --username lotti_sync_user42 \
  --output-file bundle.txt
```

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `--homeserver` | Yes | Matrix homeserver URL |
| `--admin-user` | Yes | Admin username |
| `--admin-password` | No | Admin password (default: reads `MATRIX_ADMIN_PASSWORD` env var, or prompts interactively) |
| `--username` | Yes | Localpart for the new user (e.g. `lotti_sync_user42`) |
| `--output-file` | Yes | File path to write the provisioning bundle to |
| `--display-name` | No | Display name (default: `Lotti Sync (<username>)`) |
| `--verbose` | No | Print decoded JSON (password redacted) to stderr for debugging |

### Output

The provisioning bundle is written to the file specified by `--output-file`.
Nothing sensitive is printed to stdout or stderr. Progress messages go to stderr.
Use `--verbose` to also see a decoded JSON summary (with password redacted) on
stderr for debugging.

The bundle file contains a Base64url-encoded string (no padding) that decodes to:

```json
{
  "v": 2,
  "kind": "provisioned",
  "homeServer": "https://matrix.example.com",
  "user": "@lotti_sync_user42:example.com",
  "password": "<generated>",
  "roomId": "!abcdef:example.com"
}
```

The `kind` field is the import discriminator: CLI bundles are always
`"provisioned"`, which tells the Lotti client to rotate the password on first
import (the peer-to-peer handover bundle emitted by a configured desktop uses
`"handover"` instead). Schema version 2 (and a present `kind`) are required;
the client rejects v:1 bundles, which predate the discriminator.

Paste the contents of the output file into the Lotti desktop client's
"Provisioned Sync" import field.

## What It Does

1. **Logs in as admin** to obtain an access token
2. **Generates a random password** (43 chars, cryptographically random)
3. **Creates the user** via the Synapse Admin API
4. **Obtains a short-lived user token** (10 min) via admin login-as-user
5. **Creates a private sync room** as the user, with:
   - End-to-end encryption enabled
   - `m.lotti.sync_room` state marker for room discovery
   - A 30-day `m.room.retention` policy
   - Federation disabled
6. **Re-enforces critical room state** with explicit `PUT .../state/...`
   requests for `m.room.encryption`, `m.room.name`, and `m.lotti.sync_room`,
   because some homeserver versions/setups ignore parts of `initial_state`
7. **Writes the provisioning bundle** to the specified output file

If room creation or user login fails after the user was already created, the
tool automatically deactivates the orphan account and reports the failure.

## Purging old media

Lotti uploads every synced entry as an encrypted file. The room's 30-day
retention policy lets Synapse purge old *events*, but never these files: unless
the homeserver sets `media_retention.local_media_lifetime`, they pile up until
the disk or the hosting quota is full. `purge_media.py` deletes, through the
admin API, the files uploaded before the window by every account registered on
the homeserver (deactivated and locked ones included), so it also works on a hosted
homeserver whose config you cannot change. `--user` or `--match` narrows it
down, e.g. on a server that also holds personal accounts.

```bash
export MATRIX_ADMIN_PASSWORD='<secret>'

# See what would go, for every account on the server
python purge_media.py --homeserver https://matrix.example.com --admin-user admin --dry-run

# Delete it
python purge_media.py --homeserver https://matrix.example.com --admin-user admin

# Only accounts whose localpart starts with lotti_, or only named ones
python purge_media.py --homeserver https://matrix.example.com --admin-user admin --match lotti_
python purge_media.py --homeserver https://matrix.example.com --admin-user admin \
  --user @lotti_sync_user:example.com --user @lotti_sync_other:example.com
```

| Argument | Required | Description |
|----------|----------|-------------|
| `--homeserver` | Yes | Matrix homeserver URL |
| `--admin-user` | Yes | Admin username |
| `--admin-password` | No | Admin password (default: `MATRIX_ADMIN_PASSWORD`, then a prompt) |
| `--user` | No | Only this user, as a full MXID; repeatable (default: every account) |
| `--match` | No | Only users whose localpart starts with this, e.g. `lotti_` |
| `--days` | No | Keep files uploaded in the last N days (default: 30, at least 1) |
| `--dry-run` | No | Only report how many files and MB would be deleted |

It prints how many users it covers, then one line per user, to stderr. Devices that synced within the window
lose nothing; a device offline for longer catches up from its peers, as it does
for purged events. It works a page of 100 files at a time, deleting each by ID,
ten at a time, with a progress line every 1,000, because Synapse's bulk
`DELETE /users/<id>/media` has no time filter and would take the newest uploads
with the old. If a request fails part-way, rerun the command: files already
deleted stay deleted.

## Security

- **Admin password input:** Prefer the `MATRIX_ADMIN_PASSWORD` env var or the
  interactive prompt over the `--admin-password` CLI flag, which is visible in
  shell history and process listings.
- **Output:** The bundle is written to a file (never to stdout/stderr). The
  `--verbose` flag prints a decoded JSON summary to stderr with the password
  redacted — use only for debugging.
- The admin password is used only to obtain a token; it is never stored or
  included in the output.
- The generated user password is included in the bundle. This is intentional:
  the Lotti desktop client rotates the password immediately upon import, before
  displaying the QR code for mobile setup.
- The short-lived user token (10 min) is used only for room creation and is not
  included in the output.
- MXIDs are URL-encoded in all API paths to prevent path traversal with
  localparts containing special characters (e.g. `/`).

## Development

```bash
make test          # Run all tests
make test-cov      # Run tests with coverage report
make lint          # Check linting (flake8 + isort + black)
make format        # Auto-format code (isort + black)
make clean         # Remove caches and build artifacts
```
