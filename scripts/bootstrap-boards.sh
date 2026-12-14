#!/usr/bin/env bash
set -euo pipefail
shopt -s inherit_errexit
org=${1:?Usage: bootstrap-boards.sh https://dev.azure.com/YOUR_ORG YOUR_PROJECT}
project=${2:?Project required}
[[ $org =~ ^https://dev.azure.com/[A-Za-z0-9_-]+$ && $project =~ ^[A-Za-z0-9_-]+$ ]] || { echo 'Use simple organization and project names' >&2; exit 1; }
tag=portfolio-cicd-v1
az devops project show --org "$org" --project "$project" --output none
ensure() {
  local type=$1 title=$2 parent=${3:-} ids id existing
  ids=$(az boards query --org "$org" --project "$project" --wiql "SELECT [System.Id] FROM WorkItems WHERE [System.TeamProject] = '$project' AND [System.WorkItemType] = '$type' AND [System.Title] = '$title' AND [System.Tags] CONTAINS '$tag'" --query '[].id' -o tsv)
  if [[ -z $ids ]]; then
    id=$(az boards work-item create --org "$org" --project "$project" --type "$type" --title "$title" --fields "System.Tags=$tag" --query id -o tsv)
  else
    [[ $ids =~ ^[0-9]+$ ]] || { echo 'Duplicate tagged items; review manually' >&2; return 1; }; id=$ids
  fi
  [[ $id =~ ^[0-9]+$ ]] || return 1
  if [[ -n $parent ]]; then
    existing=$(az boards work-item show --org "$org" --id "$id" --expand relations -o json | python3 -c 'import json,sys; print(" ".join(x["url"].rsplit("/",1)[-1] for x in (json.load(sys.stdin).get("relations") or []) if x["rel"]=="System.LinkTypes.Hierarchy-Reverse"))')
    if [[ -z $existing ]]; then
      az boards work-item relation add --org "$org" --id "$id" --relation-type Parent --target-id "$parent" -o none
    elif [[ $existing != "$parent" ]]; then
      echo 'Existing parent differs; refusing to change it' >&2; return 1
    fi
  fi
  echo "$type $id: $title" >&2
  printf '%s
' "$id"
}
while IFS='|' read -r epic feature story; do
  e=$(ensure Epic "$epic")
  f=$(ensure Feature "$feature" "$e")
  ensure 'User Story' "$story" "$f" >/dev/null
done <<'ITEMS'
Delivery foundations|Source control governance|Protect main and link pull requests
Continuous integration|Build quality gates|Validate ReleaseGuard and publish test results
Continuous deployment|Environment promotion|Deploy one artifact with approvals
Cloud infrastructure|Bicep provisioning|Preview and deploy Azure resources
Secure operations|Security and observability|Verify secrets scans and telemetry
Application delivery|Release readiness|Evaluate mandatory controls and risk
Application delivery|Release readiness|Compare deployed commits and export evidence
Application delivery|Recovery planning|Prepare and validate rollback procedure
ITEMS
