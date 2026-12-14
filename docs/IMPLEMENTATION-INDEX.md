# Complete implementation index

The original guide contains 17 indexed parts (numbering skips 14 and 15). All learning objectives are represented below, with changed application and safer implementation choices. Follow the linked sections of the lab guide in order. The new implementation is not an exact export of the old Azure Repos project.

| Original part | Updated practical exercise | Implementation |
|---|---|---|
| 01 Environment | Run ReleaseGuard locally; inspect health, controls and report | APPLICATION.md, app/ |
| 02 Boards as code | Create non-destructive tagged hierarchy | LAB-GUIDE Sprint 1, scripts/bootstrap-boards.sh |
| 03 Git | Clean Git workspace, work-item link, feature branch | Sprint 1 |
| 04 Source control | GitHub connection, PR ruleset; Azure Repos optional | Sprint 1 |
| 05 CI YAML | Functional API tests, JUnit, Nginx, Bicep, Trivy, artifact | Sprint 2, pipelines/build.yml |
| 06 Self-hosted agent | Isolated trusted-only agent exercise; hosted PR CI | Sprint 2 |
| 07 Build validation | Required status check; remove app.js and restore | Sprint 2 |
| 08 Nginx staging | Separate disposable VM and loopback reverse proxy | Sprint 3, deploy/ |
| 09 Environments | VM registration, branch control, independent approvals | Sprint 3 |
| 10 Multi-stage CD | One ZIP, health check and Linux rollback | Sprint 3, azure-pipelines-cd.yml |
| 11 Bicep | Compile and preview resources | Sprint 4, infra/main.bicep |
| 12 Service connection | Resource-group scoped WIF | Sprint 4 |
| 13 Cloud delivery | Gated what-if/apply, staging and production promotion | Sprint 4, pipelines/cloud-deploy.yml |
| 16 Trivy | Secret, dependency and IaC scan gates | Sprint 2, scripts/scan.sh |
| 17 Key Vault | Scoped retrieval, no printed secret; variable group optional | Sprint 5, azure-pipelines-secrets.yml |
| 18 Test Plans | Acceptance cases and real execution evidence | Sprint 5 |
| 19 Application Insights | Optional locked OpenTelemetry SDK, availability and alert verification | Sprint 5 |

The original Boards plan mentioned Docker and Azure Artifacts npm feeds. Docker is an optional local application build in this edition. Azure Artifacts is deferred because the dependency-free base app does not need a private package feed. The original static monitoring pages are replaced by functional release assurance modules. The new application and pipeline can be reviewed locally before incurring any Azure cost.
