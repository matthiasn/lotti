#!/usr/bin/env python3
"""Delete old sync media from a Synapse homeserver.

Lotti uploads every synced entry as an encrypted file. A sync room's
``m.room.retention`` policy lets Synapse purge old *events*, but never these
files: without ``media_retention`` in the homeserver config they pile up for
good. This deletes the files every local account (or the ones named, or those
whose localpart starts with ``--match``) uploaded before the retention window, through the admin API, so it also works on a hosted homeserver where
the config is out of reach.

Devices that synced inside the window lose nothing; one offline for longer
catches up from its peers, exactly as it does once events are purged.
"""

import argparse
import asyncio
import sys
from datetime import datetime, timedelta, timezone

import httpx

# Importing provision also puts services/ on sys.path for the shared core.
from provision import _resolve_admin_password

# isort: split
from shared.matrix import (
    SYNC_ROOM_RETENTION_DAYS,
    AdminCredentials,
    MediaDeletion,
    SynapseAdminClient,
    media_bytes,
)


async def purge_media(
    args: argparse.Namespace,
    *,
    transport: httpx.AsyncBaseTransport | None = None,
    now: datetime | None = None,
) -> list[MediaDeletion]:
    """Delete (or with ``--dry-run`` only count) each user's media older than the window.

    Args:
        args: CLI arguments (homeserver, admin_user, admin_password, users,
              match, days, dry_run). With no ``users`` every local account
              is purged; ``match`` keeps only localparts starting with it.
        transport: Optional HTTP transport for testing.
        now: The moment the window is measured back from; the current time
             when ``None``.

    Returns:
        One result per purged user. On a dry run it counts what would be
        deleted.

    Raises:
        httpx.HTTPStatusError: If any Synapse call returns an error status.
    """
    cutoff = (now or datetime.now(timezone.utc)) - timedelta(days=args.days)
    cutoff_ms = int(cutoff.timestamp() * 1000)
    client = SynapseAdminClient(
        AdminCredentials(
            homeserver=args.homeserver,
            admin_user=args.admin_user,
            admin_password=args.admin_password,
        ),
        transport=transport,
        log=lambda message: print(message, file=sys.stderr),
    )

    results = []
    try:
        users = [
            user
            for user in args.users or await client.list_local_users()
            if user[1:].startswith(args.match)
        ]
        print(f"{len(users)} user(s) to purge", file=sys.stderr)
        for user in users:
            if args.dry_run:
                media = await client.list_user_media_before(user, cutoff_ms)
                result = MediaDeletion(
                    user_mxid=user, deleted_count=len(media), deleted_bytes=media_bytes(media)
                )
            else:
                result = await client.delete_user_media(user, cutoff_ms)
            verb = "would delete" if args.dry_run else "deleted"
            print(
                f"{user}: {verb} {result.deleted_count} file(s), "
                f"{result.deleted_bytes / 1_000_000:.1f} MB, "
                f"uploaded before {cutoff:%Y-%m-%d %H:%M} UTC",
                file=sys.stderr,
            )
            results.append(result)
    finally:
        await client.aclose()
    return results


def _mxid(value: str) -> str:
    """Accept only a full Matrix ID: its server name is where the media lives."""
    if not value.startswith("@") or ":" not in value:
        raise argparse.ArgumentTypeError(
            f"{value!r} is not a full Matrix ID like @lotti_sync_user:example.com"
        )
    return value


def _days(value: str) -> int:
    """At least one day, so files other devices have not fetched yet survive."""
    days = int(value)
    if days < 1:
        raise argparse.ArgumentTypeError("--days must be at least 1")
    return days


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Delete Lotti sync media older than the retention window.",
    )
    parser.add_argument(
        "--homeserver",
        required=True,
        help="Matrix homeserver URL (e.g. https://matrix.example.com)",
    )
    parser.add_argument(
        "--admin-user",
        required=True,
        help="Admin username for the homeserver",
    )
    parser.add_argument(
        "--admin-password",
        default="",
        help=(
            "Admin password (default: reads MATRIX_ADMIN_PASSWORD env var, "
            "or prompts interactively)"
        ),
    )
    parser.add_argument(
        "--user",
        dest="users",
        action="append",
        type=_mxid,
        help="Only purge this user, as a full MXID; repeat for several (default: every local user)",
    )
    parser.add_argument(
        "--match",
        default="",
        help="Only purge users whose localpart starts with this, e.g. lotti_",
    )
    parser.add_argument(
        "--days",
        type=_days,
        default=SYNC_ROOM_RETENTION_DAYS,
        help=f"Keep media uploaded in the last N days (default: {SYNC_ROOM_RETENTION_DAYS})",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        default=False,
        help="Only report what would be deleted",
    )

    args = parser.parse_args()

    try:
        args.admin_password = _resolve_admin_password(args)
    except (EOFError, KeyboardInterrupt):
        print("\nAborted: no password provided.", file=sys.stderr)
        sys.exit(1)

    try:
        asyncio.run(purge_media(args))
    except httpx.HTTPStatusError as exc:
        print(
            f"\nHTTP error: {exc.response.status_code} {exc.response.text}",
            file=sys.stderr,
        )
        sys.exit(1)
    except httpx.RequestError as exc:
        print(f"\nRequest error: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
