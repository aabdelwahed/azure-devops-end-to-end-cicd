# Modernization and source mapping

Based on Ahmed Abdelwahed's Azure DevOps Complete Project Guide, 45 pages, five sprints, 17 indexed parts. The full functional public edition is newly authored and does not contain the original source files or screenshots. ReleaseGuard replaces the original monitoring portal with an interactive release-readiness application.

| Original scope | Public implementation |
|---|---|
| Sprint 1 (parts 1–4): Boards, Git, Azure Repos | Tagged non-deleting Epic/Feature/Story bootstrap, GitHub primary source, optional Azure Repos, protected main, secure Git authentication, separate workspace |
| Sprint 2 (parts 5–7): CI and self-hosted agent | Node 24, hosted default or isolated private CI agent, JUnit, Nginx config test, Bicep compilation, required PR build |
| Sprint 3 (parts 8–10): Nginx staging and production | Two disposable Linux VMs, environment VM resources, no broad sudo, same release artifact, health-based rollback |
| Sprint 4 (parts 11–13): Bicep and Azure deployment | WIF, what-if review stage, gated apply, shared paid B1 Linux plan, separate cloud apps, HTTPS and disabled basic publishing auth |
| Sprint 5 (parts 16–19): Trivy, Key Vault, Test Plans, App Insights | Digest-reviewed scanner, separate secret retrieval pipeline, manual acceptance plan, optional OpenTelemetry recipe |

Original guide used a local web directory as Git workspace, plaintext PAT storage, broad sudo, hardcoded credential examples, and a Trivy repository with GPG verification disabled. These are not carried forward. The original cloud template targeted Node 20; the new application targets Node 24. The original five delivery stages become six by separating infrastructure preview from apply, plus a build stage. Azure Artifacts npm feed remains an optional future exercise (not required by the dependency-free base app).

## Reference documentation (reviewed December 2026)

- Microsoft Learn: [Azure Pipelines](https://learn.microsoft.com/azure/devops/pipelines/)
- [Azure Resource Manager service connections and WIF](https://learn.microsoft.com/azure/devops/pipelines/library/connect-to-azure)
- [Node.js task runners](https://learn.microsoft.com/azure/devops/pipelines/agents/nodejs-runners)
- [Approvals and checks](https://learn.microsoft.com/azure/devops/pipelines/process/checks)
- [VM resources in environments](https://learn.microsoft.com/azure/devops/pipelines/process/environments-virtual-machines)
- [Node.js on App Service](https://learn.microsoft.com/azure/app-service/containers/configure-language-nodejs)
- [Azure CLI webapp commands](https://learn.microsoft.com/cli/azure/webapp)
- [Azure Monitor OpenTelemetry](https://learn.microsoft.com/azure/azure-monitor/app/opentelemetry-overview)
- [Trivy ARM template scanning](https://trivy.dev/docs/v0.56/guide/coverage/iac/azure-arm/)

The original article link is deliberately deferred until its downloadable guide is sanitized. No live Azure deployment, cloud credentials, or production evidence is included.
