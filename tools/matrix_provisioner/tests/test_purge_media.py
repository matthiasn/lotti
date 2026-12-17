"""Tests for the sync media purge tool."""

import argparse
import asyncio
from datetime import datetime, timedelta, timezone

import httpx
import pytest

# Importing purge_media is what puts services/ on sys.path.
from purge_media import _days, _mxid, purge_media
from tests.conftest import FakeMediaStore, make_args, media_rows

# isort: split
from shared.matrix.admin_client import DELETE_CONCURRENCY

USER = "@lotti_user:example.com"
NOW = datetime(2026, 12, 17, 12, 0, tzinfo=timezone.utc)
OLD_MS = int((NOW - timedelta(days=45)).timestamp() * 1000)
FRESH_MS = int((NOW - timedelta(days=2)).timestamp() * 1000)


def purge_args(**overrides) -> argparse.Namespace:
    return make_args(**{"users": [USER], "match": "", "days": 30, "dry_run": False, **overrides})


def remaining_ids(store: FakeMediaStore, user: str = USER) -> set[str]:
    return {row["media_id"] for row in store.media[user]}


@pytest.mark.anyio
async def test_purge_deletes_only_media_older_than_the_window():
    """Synapse's bulk per-user delete ignores before_ts; fresh uploads must survive."""
    store = FakeMediaStore({USER: media_rows("old", 250, OLD_MS) + media_rows("new", 3, FRESH_MS)})

    [result] = await purge_media(purge_args(), transport=store.transport, now=NOW)

    assert remaining_ids(store) == {"new0", "new1", "new2"}
    assert (result.deleted_count, result.deleted_bytes) == (250, 250_000)


@pytest.mark.anyio
async def test_dry_run_counts_without_deleting():
    store = FakeMediaStore(
        {USER: media_rows("old", 4, OLD_MS, 500) + media_rows("new", 1, FRESH_MS)}
    )

    [result] = await purge_media(purge_args(dry_run=True), transport=store.transport, now=NOW)

    assert (result.deleted_count, result.deleted_bytes) == (4, 2000)
    assert len(store.media[USER]) == 5
    assert not [r for r in store.requests if r.method == "DELETE"]


@pytest.mark.anyio
async def test_listing_stops_at_the_first_page_past_the_cutoff():
    """An account with years of fresh files is not paged to the end for a few old ones."""
    store = FakeMediaStore(
        {USER: media_rows("old", 150, OLD_MS) + media_rows("new", 500, FRESH_MS)}
    )

    await purge_media(purge_args(dry_run=True), transport=store.transport, now=NOW)

    listings = [r for r in store.requests if r.method == "GET"]
    assert len(listings) == 2
    assert listings[0].url.params["order_by"] == "created_ts"
    assert listings[0].url.params["dir"] == "f"


@pytest.mark.anyio
async def test_each_user_is_purged_under_their_own_server():
    other = "@second_user:example.org"
    store = FakeMediaStore(
        {
            USER: media_rows("a", 2, OLD_MS),
            other: media_rows("b", 1, OLD_MS) + media_rows("keep", 1, FRESH_MS),
        }
    )

    results = await purge_media(purge_args(users=[USER, other]), transport=store.transport, now=NOW)

    assert [r.deleted_count for r in results] == [2, 1]
    assert remaining_ids(store) == set()
    assert remaining_ids(store, other) == {"keep0"}
    deletes = {r.url.path for r in store.requests if r.method == "DELETE"}
    assert "/_synapse/admin/v1/media/example.org/b0" in deletes


@pytest.mark.anyio
async def test_without_users_every_local_account_is_purged():
    """Deactivated and locked accounts included: their files still count against the disk."""
    gone = "@gone_user:example.com"
    locked = "@locked_user:example.com"
    store = FakeMediaStore(
        {
            USER: media_rows("a", 2, OLD_MS) + media_rows("keep", 1, FRESH_MS),
            gone: media_rows("b", 3, OLD_MS),
            locked: media_rows("c", 1, OLD_MS),
        },
        deactivated={gone},
        locked={locked},
    )

    results = await purge_media(purge_args(users=None), transport=store.transport, now=NOW)

    assert {r.user_mxid: r.deleted_count for r in results} == {USER: 2, gone: 3, locked: 1}
    assert remaining_ids(store) == {"keep0"}
    assert remaining_ids(store, gone) == set()


@pytest.mark.anyio
async def test_match_keeps_only_localparts_starting_with_it():
    personal = "@me:example.com"
    store = FakeMediaStore(
        {
            USER: media_rows("a", 1, OLD_MS),
            "@lotti_other:example.com": media_rows("b", 1, OLD_MS),
            personal: media_rows("mine", 1, OLD_MS),
        }
    )

    results = await purge_media(
        purge_args(users=None, match="lotti_"), transport=store.transport, now=NOW
    )

    assert sorted(r.user_mxid for r in results) == ["@lotti_other:example.com", USER]
    assert remaining_ids(store, personal) == {"mine0"}


@pytest.mark.anyio
async def test_the_user_listing_is_followed_to_the_last_page():
    store = FakeMediaStore({f"@user{i:03}:example.com": [] for i in range(150)})

    results = await purge_media(
        purge_args(users=None, dry_run=True), transport=store.transport, now=NOW
    )

    assert len(results) == 150
    listings = [r for r in store.requests if r.url.path == "/_synapse/admin/v2/users"]
    assert len(listings) == 2


@pytest.mark.anyio
async def test_a_row_without_an_upload_time_is_kept():
    store = FakeMediaStore({USER: [{"media_id": "undated", "media_length": 9}]})

    [result] = await purge_media(purge_args(), transport=store.transport, now=NOW)

    assert result.deleted_count == 0
    assert remaining_ids(store) == {"undated"}


@pytest.mark.anyio
async def test_a_file_synapse_does_not_remove_is_not_counted(caplog):
    store = FakeMediaStore({USER: media_rows("old", 2, OLD_MS)}, undeletable={"old1"})

    [result] = await purge_media(purge_args(), transport=store.transport, now=NOW)

    assert (result.deleted_count, result.deleted_bytes) == (1, 1000)
    assert remaining_ids(store) == {"old1"}
    assert "did not delete old1" in caplog.text


@pytest.mark.anyio
@pytest.mark.parametrize("dry_run", [True, False])
async def test_a_reserved_upload_without_a_length_counts_as_zero_bytes(dry_run):
    """Synapse lists reserved, never-uploaded IDs with a null media_length."""
    reserved = {"media_id": "reserved", "created_ts": OLD_MS, "media_length": None}
    store = FakeMediaStore({USER: [reserved, *media_rows("old", 1, OLD_MS)]})

    [result] = await purge_media(purge_args(dry_run=dry_run), transport=store.transport, now=NOW)

    assert (result.deleted_count, result.deleted_bytes) == (2, 1000)


@pytest.mark.anyio
async def test_deletions_overlap_up_to_the_concurrency_limit():
    """One round trip at a time takes hours for 100k+ files on a remote homeserver."""
    store = FakeMediaStore({USER: media_rows("old", 25, OLD_MS)})
    in_flight = peak = 0

    async def handler(request: httpx.Request) -> httpx.Response:
        nonlocal in_flight, peak
        if request.method != "DELETE":
            return store.handler(request)
        in_flight += 1
        peak = max(peak, in_flight)
        await asyncio.sleep(0)  # yield, so the rest of the batch can start
        in_flight -= 1
        return store.handler(request)

    [result] = await purge_media(purge_args(), transport=httpx.MockTransport(handler), now=NOW)

    assert result.deleted_count == 25
    assert peak == DELETE_CONCURRENCY


@pytest.mark.anyio
async def test_progress_is_reported_every_thousand_files(capsys):
    store = FakeMediaStore({USER: media_rows("old", 1205, OLD_MS)})

    await purge_media(purge_args(), transport=store.transport, now=NOW)

    err = capsys.readouterr().err
    assert f"{USER}: 1000 file(s) processed" in err
    assert "2000 file(s)" not in err


@pytest.mark.anyio
async def test_each_page_is_deleted_before_the_next_is_read():
    """145k files are not listed up front: deletion starts after the first page."""
    store = FakeMediaStore({USER: media_rows("old", 250, OLD_MS) + media_rows("new", 3, FRESH_MS)})

    [result] = await purge_media(purge_args(), transport=store.transport, now=NOW)

    methods = [r.method for r in store.requests if r.url.path != "/_matrix/client/v3/login"]
    assert methods[:2] == ["GET", "DELETE"]
    assert methods.count("GET") == 3
    assert result.deleted_count == 250


@pytest.mark.anyio
async def test_a_file_synapse_keeps_does_not_stall_the_pages_behind_it():
    """Refused files stay first in the listing; the next page must start past them."""
    refused = {f"old{i}" for i in range(100)}
    store = FakeMediaStore({USER: media_rows("old", 150, OLD_MS)}, undeletable=refused)

    [result] = await purge_media(purge_args(), transport=store.transport, now=NOW)

    assert result.deleted_count == 50
    assert remaining_ids(store) == refused


@pytest.mark.anyio
async def test_a_rejected_delete_stops_the_run():
    def handler(request: httpx.Request) -> httpx.Response:
        if request.method == "DELETE":
            return httpx.Response(403, json={"errcode": "M_FORBIDDEN"})
        return store.handler(request)

    store = FakeMediaStore({USER: media_rows("old", 1, OLD_MS)})

    with pytest.raises(httpx.HTTPStatusError):
        await purge_media(purge_args(), transport=httpx.MockTransport(handler), now=NOW)


def test_a_localpart_is_refused():
    with pytest.raises(argparse.ArgumentTypeError):
        _mxid("lotti_user")
    assert _mxid(USER) == USER


def test_a_window_under_one_day_is_refused():
    with pytest.raises(argparse.ArgumentTypeError):
        _days("0")
    assert _days("7") == 7
