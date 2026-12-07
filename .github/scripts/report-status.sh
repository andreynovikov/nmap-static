#!/usr/bin/env bash
#
# Copyright (c) 2026 Andrey Novikov
# Licensed under the Nmap Public Source License v0.95; see LICENSE and NOTICE.
#
# report-status.sh CONTEXT STATE
#
# CI helper for pull-request.yml: set the commit status CONTEXT on the commit
# being checked ($GITHUB_SHA) and link it to the current run. STATE is
# pending, or a job status (success, failure, cancelled), which is mapped to
# a commit status state. Needs GH_TOKEN with statuses: write.

set -euo pipefail

CONTEXT=${1:?usage: report-status.sh CONTEXT STATE}
STATE=${2:?usage: report-status.sh CONTEXT STATE}

case $STATE in
    pending) state=pending; description="Running" ;;
    success) state=success; description="Passed" ;;
    failure) state=failure; description="Failed" ;;
    *)       state=error;   description="Job $STATE" ;;
esac

gh api -X POST "repos/$GITHUB_REPOSITORY/statuses/$GITHUB_SHA" \
    -f state="$state" -f context="$CONTEXT" -f description="$description" \
    -f target_url="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID" \
    --jq '"\(.context): \(.state)"'
