"""Read-only GitHub.com checks for a COMMENT review or one inline comment."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

INLINE_FIELDS = {"path", "line", "side", "body"}
RANGE_FIELDS = INLINE_FIELDS | {"start_line", "start_side"}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def get(endpoint, pages=False):
    args = ["gh", "api", "--hostname", "github.com", "--method", "GET", endpoint]
    if pages:
        args.extend(["--paginate", "--slurp"])
    data = json.loads(subprocess.check_output(args))
    return [item for page in data for item in page] if pages else data


def in_diff(patch, side, start, end):
    """Require one visible span in a single hunk, including a changed line."""
    marker, group = ("+", 2) if side == "RIGHT" else ("-", 1)
    number = None
    for line in (patch or "").split("\n"):
        hunk = re.match(r"^@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@", line)
        if hunk:
            number = int(hunk[group])
            if number > start:
                return False
            changed = False
            continue
        if number is None or not line.startswith((marker, " ")):
            continue
        if number >= start:
            if side == "LEFT" and line.startswith(" "):
                return False
            changed = changed or line.startswith(marker)
            if number == end:
                return changed
        number += 1
    return False


def check_location(comment, patch):
    side, end = comment["side"], comment["line"]
    require(side in ("LEFT", "RIGHT"), "Expected LEFT or RIGHT")
    if re.search(r"^`{3,}suggestion\b", comment["body"], re.MULTILINE):
        require(side == "RIGHT", "Select the updated code for a suggestion")
    require(type(end) is int and end > 0, "Expected a positive integer line")
    start = comment.get("start_line", end)
    if "start_line" in comment:
        require(comment["start_side"] == side, "Keep the range on one side of the diff")
        require(type(start) is int and 0 < start < end, "Expected start_line before line")
    require(in_diff(patch, side, start, end), f"Unverified anchor at {comment['path']} {side} {start}-{end}")


def nonempty(value):
    return isinstance(value, str) and value.strip()


def review_text(payload):
    """Apply the same anchor checks when the author chose inline comments only."""
    require(isinstance(payload, dict), "Expected a JSON object")
    if "commit_id" in payload and set(payload) - {"commit_id"} in (INLINE_FIELDS, RANGE_FIELDS):
        return None, [{k: v for k, v in payload.items() if k != "commit_id"}]
    require(set(payload) <= {"commit_id", "event", "body", "comments"}, "Unsupported review fields")
    require(payload.get("event") == "COMMENT" and nonempty(payload.get("body")), "Expected COMMENT and a summary")
    comments = payload.get("comments", [])
    require(isinstance(comments, list), "Expected a list of comments")
    return payload["body"], comments


def check(repo, number, base, payload):
    require(re.fullmatch(r"[\w.-]+/[\w.-]+", repo) and number > 0, "Expected OWNER/REPO and a positive PR number")
    summary, comments = review_text(payload)
    head = payload.get("commit_id")
    endpoint = f"repos/{repo}/pulls/{number}"
    reviews = get(endpoint + "/reviews?per_page=100", pages=True)
    require(not any(r["state"] == "PENDING" for r in reviews), "Inspect the pending review first")
    for review in reviews:
        if summary and review.get("commit_id") == head and review.get("body") == summary:
            raise ValueError("The same summary is already on this revision")
    if comments:
        files = get(endpoint + "/files?per_page=100", pages=True)
        patches = {f["filename"]: f.get("patch") for f in files}
        existing = get(endpoint + "/comments?per_page=100", pages=True)
        seen = {(c["path"], c["body"].strip()) for c in existing}
        for comment in comments:
            require(isinstance(comment, dict) and set(comment) in (INLINE_FIELDS, RANGE_FIELDS),
                    "Expected path, side, line and body, with optional start_line and start_side")
            path = comment["path"]
            require(nonempty(path) and nonempty(comment["body"]), "Empty path or inline comment")
            check_location(comment, patches.get(path))
            key = (path, comment["body"].strip())
            require(key not in seen, f"Repeated comment on {path}")
            seen.add(key)
    pr = get(endpoint)
    require(pr["state"] == "open", "PR is no longer open")
    require(pr["base"]["sha"] == base and pr["head"]["sha"] == head, "Base or head changed. Recheck the diff.")
    print(f"Checked {pr['html_url']} at {head}, {len(comments)} inline comments. Nothing posted.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repo")
    parser.add_argument("number", type=int)
    parser.add_argument("base", help="Full base SHA at review time")
    parser.add_argument("payload", type=Path)
    args = parser.parse_args()
    try:
        check(args.repo, args.number, args.base, json.loads(args.payload.read_text(encoding="utf-8")))
    except (ValueError, OSError, subprocess.CalledProcessError, KeyError, TypeError) as error:
        sys.exit(f"Review preflight failed. {error}")
