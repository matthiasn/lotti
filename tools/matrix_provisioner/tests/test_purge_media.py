"""Tests for the sync media purge tool."""

import argparse
from datetime import datetime, timedelta, timezone

import httpx
import pytest

from purge_media import _days, _mxid, purge_media
from tests.conftest import FakeMediaStore, make_args, media_rows

USER = "@lotti_user:example.com"
NOW = datetime(2026, 12, 17, 12, 0, tzinfo=timezone.utc)
OLD_MS = int((NOW - timedelta(days=45)).timestamp() * 1000)
FRESH_MS = int((NOW - timedelta(days=2)).timestamp() * 1000)


def purge_args(**overrides) -> argparse.Namespace:
    return make_args(**{"users": [USER], "days": 30, "dry_run": False, **overrides})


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
