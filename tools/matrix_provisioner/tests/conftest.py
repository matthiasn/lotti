"""Pytest configuration and shared fixtures."""

import argparse
import base64
import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote

import httpx
import pytest

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent.parent))

# Configure pytest-asyncio
pytest_plugins = ["pytest_asyncio"]


def synapse_handler(request: httpx.Request) -> httpx.Response:
    """Mock Synapse responses for the full provisioning flow.

    Path segments are URL-decoded before matching so that percent-encoded
    MXIDs (e.g. ``%40user%3Aserver``) are handled correctly.

    A GET on the user endpoint 404s: the provisioner reads that as "the
    localpart is free". Modelling it is the point rather than a detail — the
    real endpoint is an upsert on PUT, so a mock that reported every user as
    existing (or every user as absent regardless of state) would hide whether
    the guard against overwriting a live account works.
    """
    path = unquote(request.url.path)

    if path == "/_matrix/client/v3/login":
        return httpx.Response(
            200,
            json={
                "access_token": "admin_tok_123",
                "user_id": "@admin:example.com",
            },
        )

    if path.startswith("/_synapse/admin/v2/users/"):
        if request.method == "GET":
            return httpx.Response(404, json={"errcode": "M_NOT_FOUND"})
        return httpx.Response(200, json={})

    if path.startswith("/_synapse/admin/v1/users/") and path.endswith("/login"):
        return httpx.Response(
            200,
            json={"access_token": "user_tok_456"},
        )

    if path == "/_matrix/client/v3/createRoom":
        return httpx.Response(
            200,
            json={"room_id": "!test_room:example.com"},
        )

    if "/_matrix/client/v3/rooms/" in path and "/state/" in path:
        return httpx.Response(200, json={"event_id": "$fake_event"})

    return httpx.Response(404)


@pytest.fixture
def mock_transport():
    """Provide an httpx MockTransport backed by the Synapse handler."""
    return httpx.MockTransport(synapse_handler)


@pytest.fixture
def tracking_transport():
    """Provide a MockTransport that records all requests for inspection.

    Returns a (transport, requests_seen) tuple.
    """
    requests_seen: list[httpx.Request] = []

    def handler(request: httpx.Request) -> httpx.Response:
        requests_seen.append(request)
        return synapse_handler(request)

    return httpx.MockTransport(handler), requests_seen


class FakeMediaStore:
    """In-memory model of Synapse's per-user media admin endpoints.

    It answers the way Synapse does, which is the point of it: the listing is
    paged by offset in upload order, and the per-user bulk DELETE takes no time
    filter, so it ignores a ``before_ts`` and removes the oldest page whole. A
    client that leans on that parameter deletes fresh uploads here as it would
    on a real homeserver.
    """

    def __init__(
        self,
        media_by_user: dict[str, list[dict]],
        undeletable: set[str] = frozenset(),
        deactivated: set[str] = frozenset(),
        locked: set[str] = frozenset(),
    ):
        self.media = media_by_user
        # IDs Synapse answers 200 for without removing, as on a filesystem error.
        self.undeletable = undeletable
        # Accounts the user list only shows when asked for deactivated=true or locked=true.
        self.hidden = {"deactivated": deactivated, "locked": locked}
        self.requests: list[httpx.Request] = []

    def handler(self, request: httpx.Request) -> httpx.Response:
        self.requests.append(request)
        path = unquote(request.url.path)

        if path == "/_synapse/admin/v2/users" and request.method == "GET":
            names = sorted(
                user
                for user in self.media
                if all(
                    request.url.params.get(flag) == "true" or user not in users
                    for flag, users in self.hidden.items()
                )
            )
            start = int(request.url.params.get("from", 0))
            page = names[start : start + int(request.url.params.get("limit", 100))]
            body = {"users": [{"name": name} for name in page], "total": len(names)}
            if start + len(page) < len(names):
                body["next_token"] = str(start + len(page))
            return httpx.Response(200, json=body)

        user = re.fullmatch(r"/_synapse/admin/v1/users/([^/]+)/media", path)
        if user:
            rows = sorted(self.media.get(user[1], []), key=lambda row: row.get("created_ts", 0))
            start = int(request.url.params.get("from", 0))
            page = rows[start : start + int(request.url.params.get("limit", 100))]
            if request.method == "DELETE":
                gone = {row["media_id"] for row in page}
                self.media[user[1]] = [r for r in rows if r["media_id"] not in gone]
                return httpx.Response(200, json={"deleted_media": sorted(gone), "total": len(gone)})
            body: dict = {"media": page, "total": len(rows)}
            if start + len(page) < len(rows):
                body["next_token"] = start + len(page)
            return httpx.Response(200, json=body)

        one = re.fullmatch(r"/_synapse/admin/v1/media/([^/]+)/([^/]+)", path)
        if one and request.method == "DELETE":
            if one[2] in self.undeletable:
                return httpx.Response(200, json={"deleted_media": [], "total": 0})
            for owner, rows in self.media.items():
                if owner.split(":", 1)[1] == one[1] and any(r["media_id"] == one[2] for r in rows):
                    self.media[owner] = [r for r in rows if r["media_id"] != one[2]]
                    return httpx.Response(200, json={"deleted_media": [one[2]], "total": 1})
            return httpx.Response(404, json={"errcode": "M_NOT_FOUND"})

        return synapse_handler(request)

    @property
    def transport(self) -> httpx.MockTransport:
        return httpx.MockTransport(self.handler)


def media_rows(prefix: str, count: int, created_ts: int, length: int = 1000) -> list[dict]:
    """``count`` media rows uploaded at ``created_ts``, as Synapse lists them."""
    return [
        {"media_id": f"{prefix}{i}", "created_ts": created_ts, "media_length": length}
        for i in range(count)
    ]


def make_args(**overrides) -> argparse.Namespace:
    """Build a default CLI args namespace with optional overrides."""
    defaults = {
        "homeserver": "https://matrix.example.com",
        "admin_user": "admin",
        "admin_password": "admin_secret",
        "username": "lotti_user",
        "display_name": "",
        "output_file": None,
        "verbose": False,
    }
    defaults.update(overrides)
    return argparse.Namespace(**defaults)


def decode_bundle(b64: str) -> dict:
    """Decode a Base64url provisioning bundle (with or without padding)."""
    padded = b64 + "=" * (-len(b64) % 4)
    return json.loads(base64.urlsafe_b64decode(padded))
