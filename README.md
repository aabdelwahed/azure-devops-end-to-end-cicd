# Azure DevOps End-to-End CI/CD — ReleaseGuard

**v1.0 · Full functional portfolio edition**

ReleaseGuard is a release-readiness and deployment operations application developed as a modernized reconstruction of Ahmed Abdelwahed's five-sprint Azure DevOps lab. It replaces the original static monitoring portal with a working, dependency-free Node.js application. The project demonstrates secure software delivery from planning and pull requests through testing, infrastructure provisioning, staging, production, and operational verification.

## Application

- Live application health, running Git commit, runtime and process uptime.
- Ten readiness controls with mandatory blockers, an 80% threshold and explicit HOLD / READY_FOR_REVIEW decisions.
- Staging/production commit comparison, deployment runbook and rollback planner.
- Browser-local drafts and JSON assessment export; no shared database or credential storage.
- REST API with bounded JSON input, schema validation, security headers and an explicit static asset allowlist.

The readiness assessment is advisory and operator-reported. It does not read actual Azure DevOps approval records, verify evidence references, authorize releases or execute rollback. Matching commits are not proof of identical binary artifacts; the pipeline separately checks SHA256 manifests. The health endpoint checks this application process, not the host or cloud estate.

## Architecture

```mermaid
flowchart LR
  A[Azure Boards] -. Work item linkage .-> B[GitHub / PR]
  B --> C[Azure Pipelines CI]
  C --> D[Tests / Trivy / Bicep compile]
  D --> E[Checksummed ZIP]
  E --> F[Linux staging]
  F --> G[Linux production approval]
  G --> H[Bicep what-if]
  H --> I[Infrastructure approval and apply]
  I --> J[Azure App Service staging]
  J --> K[Azure production approval]
  K --> L[Azure App Service production]
  I --> M[Key Vault / Application Insights]
  L -. Optional OpenTelemetry .-> M
```

GitHub is the primary source repository. Azure Repos is optional. CI runs on main and GitHub PRs; CD is a separate manual pipeline that rebuilds and validates once from protected main and promotes that run's single release ZIP. External approvals, branch controls and resource authorization must be configured in Azure DevOps. No production credentials belong in PR CI.

## Quick start — no Azure account required

Install Node.js 24 LTS and Git. The base app has no third-party npm dependencies.

```bash
cd app
npm ci --ignore-scripts --no-audit --no-fund
HOST=127.0.0.1 PORT=3000 npm start
```

Open http://127.0.0.1:3000. A source checkout displays `development` until packaged with a full Git commit. For a local exercise, paste the output of `git rev-parse HEAD` into Candidate commit; mark controls only after performing the corresponding checks. Use two full commit IDs to test comparison. The application saves drafts locally, and the exported report includes the operator-entered assessment and recovery plan. Do not enter secrets or personal information. Clear drafts using Reset assessment.

From the repository root, run tests:

```bash
node --test tests/app.test.cjs
bash scripts/check-nginx.sh
```

Nginx syntax validation requires Nginx. Bash, curl, Python 3, zip and unzip are required for the release tooling. To package a local release after committing:

```bash
bash scripts/package.sh .artifacts/release "$(git rev-parse HEAD)"
(cd .artifacts/release && sha256sum -c SHA256SUMS)
```

Use a new output directory for subsequent packages. Optional local container: `docker build -t releaseguard:1.0 app` then `docker run --rm -p 127.0.0.1:3000:3000 releaseguard:1.0`. This is an optional development image with a mutable base tag; review/pin the base digest and scan before distribution. The primary CD pipeline uses ZIP artifacts, not containers. Docker image build and scan have not been executed in the preparation environment.

## Full implementation

Follow [GitHub publication](docs/PUBLISH.md), [the complete five-sprint lab](docs/LAB-GUIDE.md), [17-part implementation index](docs/IMPLEMENTATION-INDEX.md), [application guide](docs/APPLICATION.md), [security notes](docs/SECURITY.md), [modernization notes](docs/MODERNIZATION.md) and [validation results](docs/VALIDATION.md).

| File | Purpose |
|---|---|
| `app/`, `tests/` | Complete ReleaseGuard UI, REST API, policy engine and automated tests |
| `azure-pipelines.yml` | CI for GitHub main and pull requests |
| `azure-pipelines-cd.yml` | Build and six delivery stages, manually queued |
| `azure-pipelines-secrets.yml` | Optional scoped Key Vault retrieval demonstration |
| `pipelines/` | Reusable build and deployment templates |
| `infra/main.bicep` | App Service, Key Vault and monitoring resources |
| `deploy/`, `scripts/` | Linux preparation, packaging, scanning and deployment |
| `docs/` | Full lab, API, evidence and security documentation |

## Security and limitations

Use a private Azure DevOps project, disposable Linux targets, reviewed scanner image digest, WIF connections scoped to the lab and independently configured approvals. Never allow untrusted PRs to run on a privileged self-hosted agent. The app has no authentication or multi-user storage; use it only for non-sensitive demonstration. The public App Service endpoints are intentional for the lab; restrict access for real operations. The shared B1 plan is not high availability. Azure incurs charges. The Key Vault demo is separate from the base app, which requires no secret. OpenTelemetry requires installing, locking and validating the SDK before activation. Cloud deployment and rollback drills remain pending.

## Provenance

Based on the author's original Azure DevOps Complete Project Guide (five sprints, 17 indexed parts). The original application source was not available in full. ReleaseGuard is newly authored, not an exact copy of the original portal. Original PDF/screenshots and sensitive environment details are excluded. Replace the original downloadable PDF with a reviewed sanitized edition before linking it publicly. No open-source license has been selected. See the validation document for the distinction between tested local functionality and pending Azure execution.
