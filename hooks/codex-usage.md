# Codex subscription usage

From a shell, pass a connection name. From an Orchid Bash tool, omit it
to use the current session's connection, including any override.

```sh
~/.config/orchid/hooks/codex-usage.py codex-astra
"$ORCHID_CONFIG/hooks/codex-usage.py"
```

The command prints JSON. Each entry in `windows` has a `limit_id`,
`window_seconds`, `remaining_percent` and `resets_at`. Both `checked_at`
and `resets_at` are UTC. Codex may report just one window.

Both global hooks in [config.json](../config.json) run the same script.
Orchid sets `ORCHID_HOOK_EVENT` to select the refresh interval.

- `on-event` skips the request if the last successful update was less
  than 120 seconds ago. The next event after that interval refreshes it.
  A long stretch without events causes no checks.
- `on-turn-end` and manual checks reuse a snapshot for up to 60 seconds,
  unless a window resets or the login file changes.

The six-second `timeout` caps each script run. Both hooks skip other
providers. To limit checks to one agent, move both entries into that
agent's hooks. Existing sessions keep their copied agent hooks.

Orchid discards hook stdout. The script saves the latest successful check
in `usage/<auth>.json` under the config root. Connections sharing one
login share that file and its refresh intervals. A failed check leaves
the file intact. Check `checked_at` when reading it directly.

The script uses Python 3 and the [Codex client's usage endpoint](https://github.com/openai/codex/blob/rust-v0.179.0/codex-rs/backend-client/src/client/rate_limit_resets.rs).
This internal endpoint can change. Orchid handles token refresh. The hook
never sends a model request or adds messages to a session.

Run the offline test with `python3 -B -m unittest discover -s test`.
