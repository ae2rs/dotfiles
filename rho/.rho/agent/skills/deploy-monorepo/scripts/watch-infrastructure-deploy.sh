#!/usr/bin/env bash
# Wait for the first `Pulumi` push run on infrastructure main that contains a
# merge commit, watch it, and print its result as JSON on stdout.
set -euo pipefail

usage() {
	echo "usage: $0 <infrastructure-main-sha>" >&2
	exit 2
}

[[ $# -eq 1 ]] || usage
repo=wesprint-io/infrastructure
workflow=main.yaml
run_json=$(mktemp)
trap 'rm -f "$run_json"' EXIT

commit=$(gh api "repos/$repo/commits/$1" --jq '"\(.sha) \(.commit.committer.date)"')
read -r sha merged_at <<<"$commit"

contains_merge() {
	[[ "$1" == "$sha" ]] && return 0
	local status
	status=$(gh api "repos/$repo/compare/$sha...$1" --jq .status)
	[[ "$status" == ahead || "$status" == identical ]]
}

# A merge right after ours cancels our run, and the newer run deploys both. So
# the oldest uncancelled run whose head contains the merge commit deploys it.
find_run() {
	local id head
	while read -r id head; do
		if contains_merge "$head"; then
			echo "$id $head"
			return
		fi
	done < <(gh api -X GET "repos/$repo/actions/workflows/$workflow/runs" \
		-f event=push -f branch=main -f created=">=$merged_at" -f per_page=100 \
		--jq '.workflow_runs | sort_by(.created_at) | .[]
			| select(.conclusion != "cancelled") | "\(.id) \(.head_sha)"')
}

deadline=$((SECONDS + 900))
while :; do
	run=$(find_run)
	if [[ -z "$run" ]]; then
		if ((SECONDS >= deadline)); then
			echo "No Pulumi push run on main contains $sha after 15 minutes." >&2
			exit 1
		fi
		echo "Waiting for a Pulumi run containing $sha..." >&2
		sleep 5
		continue
	fi
	read -r run_id run_head <<<"$run"
	echo "Watching run $run_id at $run_head" >&2
	gh run watch "$run_id" --repo "$repo" --exit-status --interval 5 >&2 || true
	gh run view "$run_id" --repo "$repo" \
		--json status,conclusion,url,headSha,event,headBranch,name,jobs >"$run_json"
	[[ "$(jq -r .conclusion "$run_json")" == cancelled ]] || break
	echo "Run $run_id was cancelled; looking for the next run containing $sha..." >&2
done

summary=$(jq -c --argjson runId "$run_id" --arg mergeSha "$sha" '{
  runId: $runId, workflowRunUrl: .url, mergeSha: $mergeSha, headSha,
  exact: (.headSha == $mergeSha), status, conclusion,
  deploymentJob: (.jobs[] | select(.name == "Deployment") | {databaseId, status, conclusion})
}' "$run_json")

if ! jq -e --arg head "$run_head" '
  .status == "completed" and
  .conclusion == "success" and
  .headSha == $head and
  .event == "push" and
  .headBranch == "main" and
  .name == "Pulumi" and
  any(.jobs[];
    .name == "Deployment" and
    .status == "completed" and
    .conclusion == "success" and
    any(.steps[]; .name == "Reject stale runs" and .status == "completed" and .conclusion == "success") and
    any(.steps[]; .name == "Pulumi up" and .status == "completed" and .conclusion == "success")
  )
' "$run_json" >/dev/null; then
	echo "Run $run_id did not succeed: $summary" >&2
	exit 1
fi

jq . <<<"$summary"
