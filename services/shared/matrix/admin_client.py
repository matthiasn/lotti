"""Synapse admin API calls behind the self-hosting tools.

Reports per-user activity and media usage, and deletes the media a sync user
uploaded before the retention window.
"""

from __future__ import annotations

import asyncio
import logging
import re
from collections.abc import Mapping
from dataclasses import dataclass
from time import time_ns
from urllib.parse import quote

import httpx

from .core import (
    ProvisioningError,
    SynapseClientBase,
    encode_mxid_for_path,
    encode_room_id_for_path,
)

logger = logging.getLogger(__name__)

#: Synapse's own page size for the per-user media listing. It caps out at this
#: many rows per call regardless of what we ask for, so the only way to cover a
#: real account is to follow the pages.
MEDIA_PAGE_SIZE = 100

#: Hard stop on media paging. At the page size above this covers a million
#: files; past it something is wrong (a homeserver that never advances its
#: cursor would otherwise loop forever).
MAX_MEDIA_PAGES = 10_000

#: Media deletions in flight at once. Each file is its own round trip, so one at
#: a time spends hours on an account holding 100k+ files.
DELETE_CONCURRENCY = 10

#: How many deleted files between progress lines.
DELETE_PROGRESS_EVERY = 1000

# Login-as-user tokens are needed for one state read only. Synapse otherwise
# makes these impersonation tokens non-expiring by default.
LOGIN_AS_USER_TOKEN_TTL_MS = 60_000

# Reusing one explicit device prevents password-validation logins from creating
# an unbounded device list if a response is lost before logout completes.
PASSWORD_CHECK_DEVICE_ID = "LOTTI_PROVISIONING_PASSWORD_CHECK"  # noqa: S105 - not a secret

# The suspension Admin API shipped as part two of MSC3823 in Synapse 1.110.0.
MIN_ACCOUNT_SUSPENSION_VERSION = (1, 110, 0)
_SYNAPSE_VERSION_PATTERN = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?=$|[ .+])")


@dataclass(frozen=True)
class UserActivity:
    """Observed sign-in activity for a provisioned account."""

    user_mxid: str
    device_count: int
    last_seen_ts: int | None
    deactivated: bool
    suspended: bool

    @property
    def has_signed_in(self) -> bool:
        """Whether the account shows any evidence of a completed sign-in.

        A freshly provisioned account has exactly one device — the short-lived
        session the provisioner used to create the sync room — which is why
        device count alone is not sufficient. ``last_seen_ts`` being set on any
        device is the reliable signal that a real client has connected.
        """
        return self.last_seen_ts is not None


@dataclass(frozen=True)
class UserMediaUsage:
    """Aggregate media statistics for a user."""

    user_mxid: str
    media_count: int
    media_length_bytes: int


@dataclass(frozen=True)
class MediaDeletion:
    """Result of deleting a user's media from the homeserver."""

    user_mxid: str
    deleted_count: int
    deleted_bytes: int


def _uploaded_before(page: list[dict], before_ts_ms: int) -> list[dict]:
    """The leading rows of an upload-ordered page that predate the cutoff.

    A row without ``created_ts`` ends the run too, rather than being counted as old.
    """
    older = []
    for item in page:
        if int(item.get("created_ts", before_ts_ms)) >= before_ts_ms:
            break
        older.append(item)
    return older


def media_bytes(media: list[dict]) -> int:
    """Total size of listed media; a reserved, never-uploaded ID has a null length."""
    return sum(int(item.get("media_length") or 0) for item in media)


@dataclass(frozen=True)
class PurgeHandle:
    """A started history purge, to be polled for completion."""

    purge_id: str
    room_id: str


@dataclass(frozen=True)
class PurgeStatus:
    """The state Synapse reports for a purge job."""

    purge_id: str
    status: str

    @property
    def is_complete(self) -> bool:
        """Whether the purge finished successfully."""
        return self.status == "complete"

    @property
    def is_failed(self) -> bool:
        """Whether the purge failed."""
        return self.status == "failed"

    @property
    def is_running(self) -> bool:
        """Whether the purge is still in progress."""
        return self.status == "active"


class SynapseAdminClient(SynapseClientBase):
    """Queries the Synapse admin API for user activity and usage stats.

    Long-lived: the service holds one instance, and both the redemption poller
    and the retention sweep call it once per user in a loop. It therefore keeps
    a single httpx client open so those loops reuse connections rather than
    completing a fresh TLS handshake per user. Call :meth:`aclose` on shutdown.
    """

    _cached_headers: dict | None = None
    _shared_client: httpx.AsyncClient | None = None
    _account_suspension_version_checked = False
    _account_suspension_endpoint_checked = False

    def _client(self) -> httpx.AsyncClient:
        """Return the shared client, opening it on first use."""
        if self._shared_client is None or self._shared_client.is_closed:
            self._shared_client = self._new_client()
        return self._shared_client

    async def aclose(self) -> None:
        """Close the shared client. Safe to call more than once."""
        if self._shared_client is not None and not self._shared_client.is_closed:
            await self._shared_client.aclose()
        self._shared_client = None

    async def _auth_headers(self, client: httpx.AsyncClient) -> dict:
        """Resolve admin auth headers, preferring a configured token.

        The password-login result is cached for the client's lifetime so a
        polling sweep does not re-login for every user.
        """
        if self._cached_headers is not None:
            return self._cached_headers

        creds = self._credentials
        if creds.admin_token:
            headers = {"Authorization": f"Bearer {creds.admin_token}"}
        else:
            resp = await client.post(
                "/_matrix/client/v3/login",
                json={
                    "type": "m.login.password",
                    "user": creds.admin_user,
                    "password": creds.admin_password,
                },
            )
            resp.raise_for_status()
            headers = {"Authorization": f"Bearer {resp.json()['access_token']}"}

        self._cached_headers = headers
        return headers

    async def get_user_activity(self, user_mxid: str) -> UserActivity:
        """Fetch device and last-seen information for a user.

        Args:
            user_mxid: Full MXID, e.g. ``@lotti_sync_user42:example.com``.

        Returns:
            The observed activity.

        Raises:
            httpx.HTTPStatusError: If Synapse returns an error status.
        """
        encoded = encode_mxid_for_path(user_mxid)
        client = self._client()
        headers = await self._auth_headers(client)

        resp = await client.get(f"/_synapse/admin/v2/users/{encoded}", headers=headers)
        resp.raise_for_status()
        deactivated = bool(resp.json().get("deactivated", False))
        suspended = bool(resp.json().get("suspended", False))

        resp = await client.get(f"/_synapse/admin/v2/users/{encoded}/devices", headers=headers)
        resp.raise_for_status()
        devices = resp.json().get("devices", [])

        seen = [d.get("last_seen_ts") for d in devices if d.get("last_seen_ts")]
        return UserActivity(
            user_mxid=user_mxid,
            device_count=len(devices),
            last_seen_ts=max(seen) if seen else None,
            deactivated=deactivated,
            suspended=suspended,
        )

    async def get_media_usage(self, user_mxid: str) -> UserMediaUsage:
        """Fetch aggregate media count and byte usage for a user.

        Follows Synapse's ``next_token`` pagination to the end. Summing only the
        first page would under-report the byte total for anyone with more than
        :data:`MEDIA_PAGE_SIZE` files while still reporting the true file count
        from ``total`` — and the retention report subtracts these figures, so a
        truncated total would make a large purge look like it reclaimed nothing.
        """
        encoded = encode_mxid_for_path(user_mxid)
        client = self._client()
        headers = await self._auth_headers(client)

        total_bytes = 0
        seen = 0
        reported_total: int | None = None
        params: dict = {"limit": MEDIA_PAGE_SIZE}

        for _ in range(MAX_MEDIA_PAGES):
            resp = await client.get(
                f"/_synapse/admin/v1/users/{encoded}/media",
                headers=headers,
                params=params,
            )
            resp.raise_for_status()
            payload = resp.json()

            media = payload.get("media", [])
            total_bytes += sum(int(item.get("media_length", 0)) for item in media)
            seen += len(media)
            if reported_total is None and "total" in payload:
                reported_total = int(payload["total"])

            next_token = payload.get("next_token")
            if next_token is None or not media:
                break
            params = {"limit": MEDIA_PAGE_SIZE, "from": next_token}
        else:
            logger.warning(
                "Stopped paging media for %s after %s pages; byte total may be "
                "short of the real figure",
                user_mxid,
                MAX_MEDIA_PAGES,
            )

        return UserMediaUsage(
            user_mxid=user_mxid,
            media_count=seen if reported_total is None else reported_total,
            media_length_bytes=total_bytes,
        )

    async def purge_room_history(self, room_id: str, purge_up_to_ts_ms: int) -> PurgeHandle:
        """Purge a sync room's history older than a timestamp.

        ``delete_local_events`` is always sent as ``True``. Lotti sync rooms are
        created with ``m.federate: False``, which makes every event in them a
        local event; with the API's default of ``False`` the purge would report
        success while reclaiming nothing.

        This deletes the homeserver's copy of the events only; devices keep
        their local data. Note that room history is the *primary* catch-up
        source for a reconnecting device (the anchored timeline walk), so the
        cutoff bounds how far back a device can resynchronise from the room.
        Gaps older than the cutoff fall through to peer-to-peer backfill.

        Args:
            room_id: The sync room to purge.
            purge_up_to_ts_ms: Unix epoch milliseconds; events strictly older
                than this are removed.

        Returns:
            A handle for polling completion.

        Raises:
            httpx.HTTPStatusError: If Synapse rejects the purge request.
            ProvisioningError: If Synapse does not return a purge ID.
        """
        encoded_room = encode_room_id_for_path(room_id)
        client = self._client()
        headers = await self._auth_headers(client)
        resp = await client.post(
            f"/_synapse/admin/v1/purge_history/{encoded_room}",
            headers=headers,
            json={
                "delete_local_events": True,
                "purge_up_to_ts": purge_up_to_ts_ms,
            },
        )
        resp.raise_for_status()
        purge_id = resp.json().get("purge_id")

        if not purge_id:
            raise ProvisioningError(f"Synapse did not return a purge_id for room {room_id}")
        return PurgeHandle(purge_id=purge_id, room_id=room_id)

    async def list_local_users(self) -> list[str]:
        """Every local account's MXID, deactivated and locked ones included: their media still takes space.

        Raises:
            httpx.HTTPStatusError: If Synapse rejects the request.
        """
        client = self._client()
        headers = await self._auth_headers(client)

        users: list[str] = []
        params: dict = {"limit": 100, "deactivated": "true", "locked": "true"}
        for _ in range(MAX_MEDIA_PAGES):
            resp = await client.get("/_synapse/admin/v2/users", headers=headers, params=params)
            resp.raise_for_status()
            payload = resp.json()

            page = payload.get("users", [])
            users += [user["name"] for user in page]
            next_token = payload.get("next_token")
            if next_token is None or not page:
                return users
            params = {**params, "from": next_token}

        logger.warning("Stopped paging users after %s pages; some were not listed", MAX_MEDIA_PAGES)
        return users

    async def list_user_media_before(self, user_mxid: str, before_ts_ms: int) -> list[dict]:
        """List the media a user uploaded strictly before a timestamp, oldest first.

        Synapse's per-user media endpoints take no time filter, so the listing
        is read in upload order and the walk stops at the first file at or past
        the cutoff. A row without ``created_ts`` stops it too, rather than being
        counted as old.

        Args:
            user_mxid: Owner of the media.
            before_ts_ms: Unix epoch milliseconds; the cutoff.

        Returns:
            Synapse's own rows (``media_id``, ``created_ts``, ``media_length``…).

        Raises:
            httpx.HTTPStatusError: If Synapse rejects the request.
        """
        client = self._client()
        headers = await self._auth_headers(client)

        older: list[dict] = []
        for _ in range(MAX_MEDIA_PAGES):
            payload = await self._oldest_media_page(client, headers, user_mxid, len(older))
            page = payload.get("media", [])
            page_older = _uploaded_before(page, before_ts_ms)
            older += page_older
            if len(page_older) < len(page) or "next_token" not in payload:
                return older

        logger.warning(
            "Stopped paging media for %s after %s pages; older files may remain",
            user_mxid,
            MAX_MEDIA_PAGES,
        )
        return older

    async def _oldest_media_page(
        self, client: httpx.AsyncClient, headers: dict, user_mxid: str, offset: int
    ) -> dict:
        """One page of a user's media in upload order, starting ``offset`` rows in."""
        resp = await client.get(
            f"/_synapse/admin/v1/users/{encode_mxid_for_path(user_mxid)}/media",
            headers=headers,
            params={
                "limit": MEDIA_PAGE_SIZE,
                "order_by": "created_ts",
                "dir": "f",
                "from": offset,
            },
        )
        resp.raise_for_status()
        return resp.json()

    async def delete_user_media(self, user_mxid: str, before_ts_ms: int) -> MediaDeletion:
        """Delete media uploaded by a user before a timestamp.

        This is what actually reclaims disk. ``purge_history`` removes events
        from the database; the uploaded files live in Synapse's separate media
        store and survive it, so trimming history alone frees very little on a
        server whose bulk is attachments.

        Safe for Lotti sync rooms specifically: each room is private,
        non-federated and has a single member, so that user's media is not
        referenced by anyone else. A device that has not downloaded a blob yet
        can still recover it peer-to-peer through media repair, on the same
        terms as event backfill — any peer still holding the file may answer.

        It works a page at a time: the oldest :data:`MEDIA_PAGE_SIZE` files are
        listed and deleted by ID, :data:`DELETE_CONCURRENCY` at a time, before
        the next page is read, so nothing is held up front and progress shows
        every :data:`DELETE_PROGRESS_EVERY` files. Synapse's bulk
        ``DELETE /users/<id>/media`` takes no time filter: it ignores a
        ``before_ts`` and deletes whatever the page holds, newest uploads
        included, so it cannot express "older than the window".

        Args:
            user_mxid: Owner of the media, a full MXID; its server name is the
                one the media is stored under.
            before_ts_ms: Unix epoch milliseconds; media uploaded strictly
                before this is deleted.

        Returns:
            How many files, and bytes, were removed.

        Raises:
            httpx.HTTPStatusError: If Synapse rejects a request. Files deleted
                before it stay deleted; a rerun picks up the rest. A file Synapse
                answers for without removing is logged and left out of the count.
        """
        server_name = quote(user_mxid.split(":", 1)[1], safe="")
        client = self._client()
        headers = await self._auth_headers(client)

        async def delete(item: dict) -> bool:
            resp = await client.delete(
                f"/_synapse/admin/v1/media/{server_name}/{quote(item['media_id'], safe='')}",
                headers=headers,
            )
            resp.raise_for_status()
            # Synapse answers 200 with an empty list when it could not remove the file.
            return item["media_id"] in resp.json().get("deleted_media", [])

        deleted: list[dict] = []
        # Files Synapse would not remove stay at the head of the listing; skip past them.
        kept = 0
        for _ in range(MAX_MEDIA_PAGES):
            # Deleted files drop out of the listing, so the next page starts at the oldest left.
            payload = await self._oldest_media_page(client, headers, user_mxid, kept)
            page = payload.get("media", [])
            older = _uploaded_before(page, before_ts_ms)
            before = len(deleted) + kept
            for start in range(0, len(older), DELETE_CONCURRENCY):
                batch = older[start : start + DELETE_CONCURRENCY]
                # Let the whole batch settle before raising, so no request outlives the client.
                outcomes = await asyncio.gather(*map(delete, batch), return_exceptions=True)
                for item, outcome in zip(batch, outcomes):
                    if isinstance(outcome, BaseException):
                        raise outcome
                    if outcome:
                        deleted.append(item)
                    else:
                        kept += 1
                        logger.warning(
                            "Synapse did not delete %s of %s", item["media_id"], user_mxid
                        )
            done = len(deleted) + kept
            if done // DELETE_PROGRESS_EVERY > before // DELETE_PROGRESS_EVERY:
                self._log(f"{user_mxid}: {done} file(s) processed")
            if len(older) < len(page) or "next_token" not in payload:
                break
        else:
            logger.warning(
                "Stopped deleting media for %s after %s pages; older files may remain",
                user_mxid,
                MAX_MEDIA_PAGES,
            )

        return MediaDeletion(
            user_mxid=user_mxid,
            deleted_count=len(deleted),
            deleted_bytes=media_bytes(deleted),
        )

    async def get_purge_status(self, purge_id: str) -> PurgeStatus:
        """Poll the status of a previously started purge."""
        client = self._client()
        headers = await self._auth_headers(client)
        resp = await client.get(
            f"/_synapse/admin/v1/purge_history_status/{encode_room_id_for_path(purge_id)}",
            headers=headers,
        )
        resp.raise_for_status()
        return PurgeStatus(purge_id=purge_id, status=resp.json().get("status", "unknown"))

    async def deactivate_user(self, user_mxid: str) -> None:
        """Deactivate a user account.

        Raises:
            ProvisioningError: If Synapse rejects the deactivation.
        """
        encoded = encode_mxid_for_path(user_mxid)
        client = self._client()
        headers = await self._auth_headers(client)
        resp = await client.put(
            f"/_synapse/admin/v2/users/{encoded}",
            headers=headers,
            json={"deactivated": True},
        )
        if not resp.is_success:
            raise ProvisioningError(f"Failed to deactivate {user_mxid} (HTTP {resp.status_code})")

    async def set_user_suspended(self, user_mxid: str, *, suspended: bool) -> None:
        """Reversibly suspend or restore a Matrix account.

        Suspension blocks sync-event sends and other mutations while retaining
        devices, encryption keys, room membership, and account data. It is the
        subscription enforcement primitive; deactivation is intentionally not.

        Raises:
            ProvisioningError: If Synapse rejects the state change.
        """
        encoded = encode_mxid_for_path(user_mxid)
        client = self._client()
        headers = await self._auth_headers(client)
        await self._require_account_suspension_version(client, headers)
        resp = await client.put(
            f"/_synapse/admin/v1/suspend/{encoded}",
            headers=headers,
            json={"suspend": suspended},
        )
        if not resp.is_success:
            action = "suspend" if suspended else "unsuspend"
            raise ProvisioningError(f"Failed to {action} {user_mxid} (HTTP {resp.status_code})")

    async def require_account_suspension_support(self) -> None:
        """Fail unless the authenticated homeserver supports account suspension.

        Subscription-enabled services call this during startup so they never
        accept a purchase that they cannot later enforce.
        """
        client = self._client()
        headers = await self._auth_headers(client)
        await self._require_account_suspension_version(client, headers)
        await self._require_account_suspension_endpoint(client, headers)

    async def _require_account_suspension_endpoint(
        self,
        client: httpx.AsyncClient,
        headers: dict,
    ) -> None:
        """Probe the configured endpoint without targeting a real account."""
        if self._account_suspension_endpoint_checked:
            return
        probe = await client.put(
            "/_synapse/admin/v1/suspend/not-a-matrix-user-id",
            headers=headers,
            json={"suspend": False},
        )
        try:
            error = probe.json()
        except ValueError:
            error = None
        if (
            probe.status_code == 400
            and isinstance(error, Mapping)
            and error.get("errcode") == "M_INVALID_PARAM"
        ):
            self._account_suspension_endpoint_checked = True
            return
        raise ProvisioningError(
            f"Synapse account-suspension endpoint is unavailable (HTTP {probe.status_code})"
        )

    async def _require_account_suspension_version(
        self,
        client: httpx.AsyncClient,
        headers: dict,
    ) -> None:
        if self._account_suspension_version_checked:
            return
        response = await client.get(
            "/_synapse/admin/v1/server_version",
            headers=headers,
        )
        if not response.is_success:
            raise ProvisioningError(
                "Could not verify Synapse account-suspension compatibility "
                f"(HTTP {response.status_code})"
            )
        try:
            payload = response.json()
        except ValueError as exc:
            raise ProvisioningError("Synapse returned an invalid server version") from exc
        version = payload.get("server_version") if isinstance(payload, Mapping) else None
        match = _SYNAPSE_VERSION_PATTERN.match(version) if isinstance(version, str) else None
        if match is None:
            raise ProvisioningError("Synapse returned an invalid server version")
        parsed = tuple(int(part) for part in match.groups())
        if parsed < MIN_ACCOUNT_SUSPENSION_VERSION:
            raise ProvisioningError("Account suspension requires Synapse 1.110.0 or newer")
        self._account_suspension_version_checked = True

    async def password_authenticates(self, user_mxid: str, password: str) -> bool:
        """Whether the supplied bootstrap password can still log in.

        A normal Matrix authentication rejection is ``False``; transport and
        homeserver failures remain errors so rotation is never confirmed from
        an inconclusive check.
        """
        client = self._client()
        resp = await client.post(
            "/_matrix/client/v3/login",
            json={
                "type": "m.login.password",
                "identifier": {"type": "m.id.user", "user": user_mxid},
                "password": password,
                "device_id": PASSWORD_CHECK_DEVICE_ID,
            },
        )
        if resp.is_success:
            payload = resp.json()
            token = payload.get("access_token") if isinstance(payload, Mapping) else None
            if not isinstance(token, str) or not token:
                raise ProvisioningError(
                    f"Synapse did not return a login token while checking {user_mxid}"
                )
            logout = await client.post(
                "/_matrix/client/v3/logout",
                headers={"Authorization": f"Bearer {token}"},
            )
            if not logout.is_success:
                raise ProvisioningError(
                    f"Could not clean up password check for {user_mxid} "
                    f"(HTTP {logout.status_code})"
                )
            return True
        if resp.status_code in (httpx.codes.UNAUTHORIZED, httpx.codes.FORBIDDEN):
            try:
                error_payload = resp.json()
            except ValueError:
                error_payload = None
            if isinstance(error_payload, Mapping) and (
                error_payload.get("errcode") == "M_FORBIDDEN"
                and error_payload.get("error") == "Invalid username or password"
            ):
                return False
        raise ProvisioningError(
            f"Could not verify password rotation for {user_mxid} (HTTP {resp.status_code})"
        )

    async def get_room_state_as_user(
        self,
        user_mxid: str,
        room_id: str,
        event_type: str,
        *,
        state_key: str = "",
    ) -> dict:
        """Read a room state event through a short-lived login-as-user token."""
        encoded_user = encode_mxid_for_path(user_mxid)
        encoded_room = encode_room_id_for_path(room_id)
        client = self._client()
        admin_headers = await self._auth_headers(client)
        token_response = await client.post(
            f"/_synapse/admin/v1/users/{encoded_user}/login",
            headers=admin_headers,
            json={
                "valid_until_ms": time_ns() // 1_000_000 + LOGIN_AS_USER_TOKEN_TTL_MS,
            },
        )
        token_response.raise_for_status()
        login_payload = token_response.json()
        token = login_payload.get("access_token") if isinstance(login_payload, Mapping) else None
        if not isinstance(token, str) or not token:
            raise ProvisioningError(f"Synapse did not return a login token for {user_mxid}")
        encoded_type = encode_room_id_for_path(event_type)
        encoded_state_key = encode_room_id_for_path(state_key)
        response = await client.get(
            f"/_matrix/client/v3/rooms/{encoded_room}/state/{encoded_type}/{encoded_state_key}",
            headers={"Authorization": f"Bearer {token}"},
        )
        if response.status_code == httpx.codes.NOT_FOUND:
            return {}
        response.raise_for_status()
        payload = response.json()
        if not isinstance(payload, dict):
            raise ProvisioningError("Synapse returned invalid room state")
        return payload
