# Validation status — ReleaseGuard v1.0

Preparation environment: Linux, Node.js 22.16.0, npm 10.9.2 and Nginx. Target runtime: Node.js 24 LTS. The test commit `aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa` was synthetic and used only for local packaging and smoke tests. No actual cloud deployment or approval is claimed.

| Check | Result |
|---|---|
| Dependency-free npm ci offline | Passed (Node 22 engine warning expected) |
| Node.js functional and HTTP tests | 27/27 passed on Node 22 |
| Readiness threshold, mandatory blockers, failed controls and missing commit | Passed |
| Malformed input, oversized body, content type, restricted routes and methods | Passed |
| Missing JavaScript asset negative test | Passed (expected test failure) |
| JUnit report generation | Passed |
| Nginx syntax check | Passed with isolated temporary config |
| Bash and JavaScript syntax | Passed |
| Six YAML files parse | Passed (not Azure DevOps schema validation) |
| Limited credential and original identifier pattern checks | Passed; not a dedicated secret scan |
| ZIP integrity and SHA256 manifest | Passed |
| Extracted ZIP smoke test | Passed: synthetic commit, required assets, readiness API HOLD |
| Browser UI end-to-end | Blocked: local Chromium navigation denied by environment policy; pending manual browser acceptance |
| Bicep compile, what-if and deployment | Pending |
| Trivy and Gitleaks live scans | Pending |
| Azure Boards bootstrap and GitHub integration | Pending live CLI/UI run |
| Azure Pipelines task compatibility and approval gates | Pending |
| Rocky target preparation, systemd deployment and rollback | Pending |
| Node 24 and Azure App Service deployment | Pending |
| Key Vault WIF, OpenTelemetry and alert delivery | Pending |
| Optional Docker build and image scan | Pending |

Local results are not evidence of a completed Azure deployment. Production readiness has not been established. The original guide documents the earlier lab; this functional reconstruction requires a fresh validation run. The optional telemetry SDK is not installed or locked in the base application.

## Browser acceptance checklist

Use a local Node 24 instance on loopback. Do not mark these as passed until executed.

1. Open the page; confirm health, runtime and all ten controls load without browser console errors.
2. Enter a valid full commit. Evaluate all pending: HOLD and 0%.
3. Mark all ten controls passed in a clearly labeled test exercise: READY_FOR_REVIEW and 100%. Change one mandatory control to pending: export disabled until re-evaluation, then HOLD at 90%.
4. Compare two different full commit IDs, then identical IDs; verify mismatch/match messages. Enter a non-sensitive recovery reference and previous commit.
5. Export JSON and verify assessment, evidence, comparison and rollback fields. Reload and verify drafts persist but evaluation must be rerun. Reset and verify draft clears.
6. Check mobile layout, keyboard navigation, error handling and no external requests. Verify the app never executes deployments or transmits evidence references to the API.
