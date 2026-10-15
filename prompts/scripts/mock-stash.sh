#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

cat <<'JSON' | "$stash_bin" set >/dev/null
{"id":"jira-101","type":"ticket","state":"open","title":"Create schema"}
{"id":"jira-102","type":"ticket","state":"open","title":"Implement API"}
{"id":"jira-103","type":"ticket","state":"closed","title":"Choose storage"}
{"id":"jira-104","type":"ticket","state":"open","title":"Write integration tests"}
{"id":"jira-105","type":"ticket","state":"open","title":"Deploy service"}
{"id":"dep-102-103","type":"dependency","from":"jira-103","to":"jira-102"}
{"id":"dep-104-102","type":"dependency","from":"jira-102","to":"jira-104"}
{"id":"dep-105-104","type":"dependency","from":"jira-104","to":"jira-105"}
JSON

echo "loaded mock tickets into $STASH_DIR"
