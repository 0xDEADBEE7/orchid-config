#!/usr/bin/env python3
"""Check Codex quota from a shell or an Orchid event or turn-end hook."""

from contextlib import closing
import fcntl
import http.client
import json
import os
from pathlib import Path
import sys
from tempfile import NamedTemporaryFile
import time


ROOT = Path(os.environ.get("ORCHID_CONFIG", Path(__file__).resolve().parents[1]))
HOOK = os.environ.get("ORCHID_HOOK_EVENT")
CODEX = "https://chatgpt.com/backend-api/codex"
EVENT_INTERVAL = 120
TTL = 60


def resource(directory, name, suffix=".json"):
    if not name or Path(name).name != name or name in (".", ".."):
        sys.exit("Invalid Orchid resource name")
    return ROOT / directory / (name + suffix)


def connection_name():
    if HOOK:
        return json.load(sys.stdin)["session"]["metadata"]["agent"]["connection"]
    if len(sys.argv) == 2:
        return sys.argv[1]
    if len(sys.argv) == 1 and "ORCHID_SESSION_ID" in os.environ:
        session = resource("sessions", os.environ["ORCHID_SESSION_ID"], "")
        return json.loads((session / "metadata.json").read_text())["agent"]["connection"]
    sys.exit("Usage: codex-usage.py CONNECTION")


def utc(seconds):
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(seconds))


def usage_window(limit_id, window):
    used = window["used_percent"]
    seconds = window["limit_window_seconds"]
    reset = window["reset_at"]
    if used < 0 or seconds <= 0 or reset <= 0:
        sys.exit("Codex returned an invalid usage window")
    return {
        "limit_id": limit_id,
        "window_seconds": seconds,
        "remaining_percent": max(0, 100 - used),
        "resets_at": utc(reset),
    }


def windows(data):
    for bucket in [data, *(data.get("additional_rate_limits") or [])]:
        limits = bucket.get("rate_limit") or {}
        for key in ("primary_window", "secondary_window"):
            if limits.get(key) is not None:
                yield usage_window(bucket.get("metered_feature", "codex"), limits[key])


def fetch(login):
    tokens = json.loads(login.read_text())
    if tokens["expires_at"] <= time.time():
        sys.exit("Codex login expired. Retry after Orchid refreshes it on the next turn.")
    headers = {
        "Authorization": "Bearer " + tokens["access_token"],
        "ChatGPT-Account-ID": tokens["account_id"],
        "Accept": "application/json",
    }
    # Keep credentials off the command line and never follow redirects.
    with closing(http.client.HTTPSConnection("chatgpt.com", timeout=4)) as client:
        client.request("GET", "/backend-api/wham/usage", headers=headers)
        with client.getresponse() as response:
            if response.status != 200:
                sys.exit(f"Codex usage unavailable (HTTP {response.status})")
            limits = list(windows(json.load(response)))
    if not limits:
        sys.exit("Codex returned no usage windows")
    return {"provider": "codex", "checked_at": utc(time.time()), "windows": limits}


def snapshot(auth, *, min_interval=0):
    login = resource("auth/tokens", auth)
    cache = resource("usage", auth)
    cache.parent.mkdir(exist_ok=True)
    # Coalesce simultaneous turns from agents sharing a login.
    with cache.with_suffix(".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        now = time.time()
        updated = cache.stat().st_mtime if cache.exists() else 0
        if min_interval and now - updated < min_interval:
            return
        if updated >= max(now - TTL, login.stat().st_mtime):
            saved = json.loads(cache.read_text())
            if saved["windows"] and all(w["resets_at"] > utc(now) for w in saved["windows"]):
                return saved
        result = fetch(login)
        with NamedTemporaryFile("w", dir=cache.parent, delete=False) as tmp:
            print(json.dumps(result, indent=2), file=tmp)
        os.replace(tmp.name, cache)
        return result


def main():
    name = connection_name()
    connection = {} if name == "echo" else json.loads(resource("connections", name).read_text())
    if not connection.get("auth") or connection.get("base_url", "").rstrip("/") != CODEX:
        if HOOK:
            return
        sys.exit("This connection does not use a Codex subscription")
    result = snapshot(connection["auth"], min_interval=EVENT_INTERVAL if HOOK == "on-event" else 0)
    if not HOOK:
        print(json.dumps(result, indent=2))


if __name__ == "__main__":
    os.umask(0o077)
    try:
        main()
    except (OSError, http.client.HTTPException) as error:
        sys.exit(f"Could not read Codex usage ({type(error).__name__})")
    except (ValueError, KeyError, TypeError, AttributeError, OverflowError):
        sys.exit("Invalid Orchid configuration or Codex usage response")
