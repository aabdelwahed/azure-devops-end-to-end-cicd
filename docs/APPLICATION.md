# ReleaseGuard application guide

## Design

The browser serves six sections in a single responsive UI. `app/server.cjs` serves allowlisted assets and the REST API; `app/readiness.cjs` owns the policy; `app/public/app.js` renders controls, evaluates them using the API, persists local drafts, compares commits and exports reports. No database or external service is required. The same application ZIP runs on Linux and Azure App Service. The optional telemetry preloader is independent of core functionality.

## Operator workflow

1. Open the dashboard and refresh live status. Record the running commit, version and health. The process uptime is not host uptime.
2. Enter the full lowercase 40-character Git SHA of the candidate. For a packaged release, Use running commit fills the current SHA. Development builds intentionally have no deployable identity.
3. Set each control to Pending, Pass or Fail. Enter only non-sensitive evidence references, e.g. a reviewed build number. Evidence is self-reported, not verified by the app.
4. Evaluate. Any failed control, any mandatory control not passed, missing candidate, or score below 80% produces HOLD. Otherwise the result is READY_FOR_REVIEW, not deployment authorization. Changing candidate, statuses or evidence invalidates the evaluation.
5. Obtain the staging and production commit IDs from their `/api/health` endpoints, then paste both into Compare. A match confirms only source commit identity; use the pipeline's manifest to verify the artifact.
6. Review the deployment runbook. Enter a previous known-good commit and recovery procedure reference in Rollback planner. No commands are executed by the app.
7. Export JSON. It contains the evaluated decision, operator-entered statuses and references, current running commit, comparison and rollback plan. The timestamp is from the browser; the report is unsigned and not an audit log. Keep it private unless reviewed and sanitized.
8. Refresh the browser to confirm local draft persistence. Reset clears the draft fields and assessment. The app does not share drafts between users, devices, staging and production origins. Browser storage can be cleared by the user or browser policy.

## API reference

| Method | Path | Response |
|---|---|---|
| GET / HEAD | `/api/health` | `status`, `commit` |
| GET / HEAD | `/api/version` | `commit`, `version`, `nodeMajor`, `uptimeSeconds` |
| GET / HEAD | `/api/controls` | Policy version and ten control definitions |
| POST | `/api/readiness` | Candidate, score, passed/pending counts, failed IDs, blockers, decision and policy version |

Readiness accepts JSON with exactly `candidate` and `statuses`. Candidate is empty or a full lowercase SHA. Statuses must contain every control exactly once by key, with values `pending`, `pass`, or `fail`. The body limit is 4096 bytes. Invalid payloads return 400, unsupported media types 415, oversized requests 413 and unsupported methods 405. No assessment data is stored on the server. The endpoint does not accept evidence or secrets.

Example: evaluate all pending controls using a real committed candidate, from the repository root with the app running:

```bash
commit=$(git rev-parse HEAD)
curl -fsS http://127.0.0.1:3000/api/controls | \
  python3 -c 'import json,sys; x=json.load(sys.stdin); print(json.dumps({"candidate":sys.argv[1],"statuses":{c["id"]:"pending" for c in x["controls"]}}))' "$commit" | \
  curl -fsS -H 'Content-Type: application/json' --data-binary @- http://127.0.0.1:3000/api/readiness
```

Expected score 0, seven mandatory blockers, HOLD. All ten passed gives 100% and READY_FOR_REVIEW with a valid candidate. Nine passed with one mandatory pending still gives HOLD. The policy is a project design choice, not a regulatory compliance score.

## Security boundary

The public demo is intentionally unauthenticated and stateless on the server. It must not contain private evidence, access tokens, customer data or real operational secrets. Browser localStorage is not encrypted credential storage. No external URL fetch or command execution is implemented. For a real team service add authentication, authorization, protected server-side persistence, audit logging, rate limiting, monitoring, threat modeling and integration with trusted pipeline APIs. Keep the actual pipeline approvals independent of this advisory tool.
