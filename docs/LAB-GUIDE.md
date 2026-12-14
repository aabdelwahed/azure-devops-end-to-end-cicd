# Azure DevOps End-to-End CI/CD — Public Lab Guide

ReleaseGuard v1.0 · December 2026 · Full functional portfolio edition

## Before you start

Use a new private Azure DevOps Services project, an Azure subscription with a budget, and two fresh Rocky Linux 10 x86_64 VMs (one staging, one production simulation). A separate CI VM is optional. The default CI and Azure jobs use Microsoft-hosted Ubuntu 24.04 agents. Ensure hosted parallel-job entitlement is available. Install current Azure CLI and Azure DevOps extension on your admin workstation, Git, Python 3, and Node.js 24 LTS. On each target, install a verified official Node.js 24 binary at `/usr/local/bin/node` (verify the signed release checksum before installation). Restrict inbound SSH to your admin IP or private network; do not open ports 80, 3000 or 8080 publicly. Agents need outbound HTTPS to Azure DevOps and approved package/artifact endpoints. Check regional Node 24 App Service support and quotas before creating paid resources.

Do not run target setup on an existing production host. All example names below are new lab names. Use your own values in the portal, never commit credentials. Azure DevOps Test Plans may require Basic + Test Plans licensing.

## Part 01 — Run the complete application locally

Follow [APPLICATION.md](APPLICATION.md) for the API, policy and user workflow. Start the application on a loopback interface and run the automated tests before provisioning any cloud resources. The app has no real SSH, sudo or backup data. It is an operational release-review tool, not a second monitoring platform. Use a real Git commit for the candidate; do not mark tests or approvals passed unless performed. The original guide's 17 parts map to the updated steps in [IMPLEMENTATION-INDEX.md](IMPLEMENTATION-INDEX.md).

## Sprint 1 — Boards and source control

1. Create a private GitHub repository `azure-devops-end-to-end-cicd` without starter files. Extract this package, review it, scan it for secrets, and push an initial `main` commit. See publication instructions in the chat or use normal Git workflow. Do not upload the original PDF or real environment files.
2. At dev.azure.com create a private project with Agile process and Git version control. Connect the Azure Boards GitHub app to only this GitHub repository (Project settings > GitHub connections). Install/authorize the Azure Pipelines GitHub app for only this repository when creating CI. GitHub is the source of truth. Optionally import the reviewed commit into Azure Repos for a separate lab; do not maintain two divergent sources. Use Git Credential Manager or SSH; never use `credential.helper store`.
3. Install the Azure DevOps CLI extension and authenticate as a user authorized to create work items:

```bash
az extension add --name azure-devops
az login
bash scripts/bootstrap-boards.sh https://dev.azure.com/YOUR_ORG YOUR_PROJECT
```

Replace the two placeholders. The script creates tagged Epics, Features and User Stories and verifies parent links. It never deletes work items. Run sequentially, not concurrently. Inspect the resulting hierarchy in Boards. If a command fails, resolve it before rerunning. Live CLI behavior has not been tested here.

4. In GitHub create a feature branch from main. Commit a change using the actual work-item ID (`AB#<id>` with the real numeric ID) and include the link in the PR description. Verify the Azure Boards development link. In GitHub Settings > Rules > Rulesets (or Branches), protect main: require PR, independent review, conversation resolution and the CI status check once available. Restrict bypass and force pushes. A GitHub ruleset does not natively require an Azure Boards work-item link; review it manually or add a separately implemented check. If using Azure Repos instead, configure required linked work item, independent review, comment resolution and build validation in branch policies. Do not use fake IDs as evidence.

## Sprint 2 — Continuous integration

1. Run the local tests in README. Nginx syntax checking uses a temporary config, not the live host config.
2. In Azure DevOps Pipelines, create a pipeline from GitHub, select the authorized repository and existing `/azure-pipelines.yml`. Use Microsoft-hosted agents for PRs. Disable fork PR builds initially (or configure explicit trusted approval and no secret exposure); never allow public fork PRs on a self-hosted agent. If using Azure Repos, select Azure Repos Git instead. Set a nonsecret pipeline variable `TRIVY_IMAGE` to a verified official `aquasec/trivy@sha256:<digest>` (replace the entire digest placeholder with the actual approved digest). Verify the release and digest through the official publisher. Record scanner version and scan date. Do not use an unreviewed `latest` image. The hosted job needs Docker and Azure CLI; the template installs Nginx and zip on the ephemeral Ubuntu agent and uses Node 24.
3. Optional self-hosted CI (trusted private branches only, not public PRs): create a private agent pool `lab-ci`, download the current supported Linux agent from Azure DevOps, verify the publisher, and register as a dedicated non-root account. Preinstall nginx, zip, unzip, Python, Azure CLI, Docker, and required agent libraries. Use a disposable VM with no production credentials; Docker access is root-equivalent. Restrict pool access to the CI pipeline. In a separate trusted-only pipeline with PR triggers disabled, pass these parameters to the build template:

```yaml
- template: pipelines/build.yml
  parameters:
    hosted: false
    buildPool:
      name: lab-ci
```

Use the hosted default for the first run if possible. Update agents and tasks to supported versions; the Node version for pipeline tasks is separate from the application runtime.

4. Run CI. It validates the required UI assets, six navigation sections, API health, readiness policy, malformed input, headers and path handling; publishes JUnit; compiles Bicep to ARM JSON; runs Trivy secret, dependency and infrastructure scans; then creates a ZIP and SHA256 manifest. Scan errors fail the build. No raw secret scan reports are published. If a gate fails, reproduce the scan in a private disposable workspace and review the finding. Do not disable the gate or use blanket ignore rules. Public lab endpoints may trigger policy findings; harden them or record a narrowly scoped, approved exception before proceeding. The dependency scan does not assess OS packages.
5. After the first GitHub PR CI run, add its exact status check as required in the main ruleset. Confirm the check belongs to Azure Pipelines. For Azure Repos instead, set Repos > Branches > main > Branch policies > Build validation to the CI pipeline, automatic and required, with immediate expiration on main updates. Azure Repos uses this policy rather than YAML `pr:` triggers. Test on a new feature branch: remove `app/public/app.js`, commit and create a PR. The test must fail and block merging. Restore the file from main, commit and confirm the PR becomes eligible only after all policies pass. Capture sanitized evidence of both runs.

## Sprint 3 — Local continuous delivery

1. On each fresh Rocky target copy the reviewed repository to a temporary admin directory. Confirm Node 24 is installed at `/usr/local/bin/node`, ports 3000/8080 are free, and no existing Nginx application is present. Run:

```bash
sudo bash scripts/prepare-linux-target.sh --fresh-lab
```

The script creates `ado-deploy`, `/opt/ado-lab/releases`, a user systemd service, a loopback Nginx reverse proxy, and enables user lingering. It changes the SELinux `httpd_can_network_connect` boolean on that lab host; SELinux remains enforcing. Nginx's distribution default site may still listen on port 80: keep inbound firewall/NSG closed. If Nginx cannot bind, inspect SELinux port policy and logs rather than disabling SELinux. The script is not an idempotent installer and may leave partial configuration on failure; use a fresh VM or review manually. Never grant the deployment agent broad sudo or Docker access.

2. In Pipelines > Environments create `local-staging` and `local-production` with one Linux VM resource each. Use the generated registration instructions on the respective VM. Review the script privately; it contains a short-lived registration token. Register under `ado-deploy`, install the service to run as that account (use the official agent service instructions with admin privileges only for installation). Do not paste the generated script into Git or chat. Verify each agent is online and belongs to the intended environment.
3. Create additional empty environments `azure-infrastructure`, `azure-staging`, `azure-production`, and optionally `lab-secrets`. Restrict each environment to the intended pipeline. Add Branch control requiring `refs/heads/main` and branch protection, and an Exclusive lock on deployment environments. Add independent manual approvals on local-production, azure-infrastructure, azure-production and lab-secrets. Configure approval checks in the UI; they are not embedded in YAML. Restrict who can queue/edit release pipelines and authorize service connections. Use branch control on the service connections as well. If you are a solo lab user, document that independent approval cannot be demonstrated without a second authorized reviewer.
4. Create a second pipeline from `/azure-pipelines-cd.yml`. It is manual-only and uses the same build template. Set `TRIVY_IMAGE`, `LAB_RG` and `LAB_PREFIX` (see Sprint 4) as fixed pipeline variables, not unrestricted queue-time inputs. Complete Sprint 4 before running the full pipeline. The local deployment stages download the current run's release, verify the manifest, extract into a unique directory, switch the `current` symlink and restart the user service. A failed health check attempts to restore the previous release and fails the stage. The first failed deployment stops the service. Keep prior releases for rollback; no automatic cleanup is included.
5. Verify each target after its stage succeeds:

```bash
curl -fsS http://127.0.0.1:8080/api/health
sudo -iu ado-deploy env XDG_RUNTIME_DIR=/run/user/$(id -u ado-deploy) systemctl --user status ado-lab.service
readlink /opt/ado-lab/current
```

For browser access, use an SSH tunnel from your workstation (`ssh -L 8080:127.0.0.1:8080 USER@YOUR_LAB_VM`), then open http://localhost:8080. The `commit` value must equal the pipeline source commit. Do not expose the Linux lab server directly.

## Sprint 4 — Bicep and Azure deployment

1. Select your subscription and a supported region. Create a dedicated resource group and check runtime availability. Example commands (replace values):

```bash
az login
az account set --subscription YOUR_SUBSCRIPTION
az webapp list-runtimes --os linux -o table
az group create -n rg-ado-cicd-lab -l YOUR_REGION
az bicep install
az bicep build --file infra/main.bicep
```

Ensure Node 24 is supported. Do not silently downgrade. Set `LAB_RG=rg-ado-cicd-lab` and `LAB_PREFIX` to a lowercase 4–12 character alphanumeric prefix in the CD pipeline. Names are generated using a resource-group hash; choose another prefix if a global name conflicts. Use the same prefix for subsequent runs.
2. Project settings > Service connections > New > Azure Resource Manager. Select app registration with workload identity federation (or an existing user-assigned managed identity with WIF). Use the new Entra issuer default. Scope the connection to the lab resource group and name it `ado-lab-arm`. The lab requires resource creation and deployment permissions (e.g. Contributor scoped to the lab group); avoid subscription-wide permissions. Do not grant access to all pipelines. Authorize only the CD pipeline. Configure Branch control and restrict connection administrators. Register required resource providers if your subscription needs it; an authorized subscription admin may be required. The deployment identity does not receive Key Vault data-plane secret access automatically.
3. Queue the CD pipeline from protected main. It runs Build -> LocalStaging -> LocalProduction -> InfraPreview -> InfraApply -> AzureStaging -> AzureProduction. Review what-if output before approving InfraApply. This stage creates or updates both cloud environments, so its approval covers infrastructure changes to production too. Use separate resource groups, identities and plans for production in a real system. Bicep creates a paid shared Linux B1 plan, two web apps, Log Analytics, Application Insights and an RBAC Key Vault with purge protection. The apps require HTTPS, disable FTP and SCM basic publishing credentials, and use the Node 24 runtime. Verify the CLI supports Entra-authenticated ZIP deployment with basic auth disabled; do not re-enable basic auth merely to bypass an error.
4. Cloud deployment jobs use the same ZIP as the local jobs, with no remote build. App Service names are read from the named deployment's outputs. After each deployment, the smoke test checks the expected commit, required assets and readiness API. Approve AzureProduction only after reviewing staging results. The Bicep compile, what-if, Trivy gates, cloud deployment and approvals still require a real run.
5. Rollback: retain a previously approved successful artifact and its manifest. For a local rollback, redeploy that artifact using `deploy-local.sh` as `ado-deploy` on the intended VM under an approved release procedure. For Azure, download the exact earlier run's release, verify `sha256sum -c SHA256SUMS`, use an authorized operator/approved pipeline to run `az webapp deploy -g YOUR_RG -n YOUR_APP --src-path app.zip --type zip --clean true --restart true`, then `bash smoke.sh https://YOUR_APP_HOST "$(cat COMMIT)"`. This is a manual rollback, not a slot swap or automated cloud rollback. Do not roll back incompatible infrastructure without a separate review.

## Sprint 5 — Security, testing and observability

### Key Vault

The base application does not need a database password or API key. The separate optional pipeline demonstrates real scoped retrieval without inventing an application secret. After InfraApply, read the vault name from the deployment outputs. Use an authorized admin to grant yourself Key Vault Secrets Officer temporarily if needed. Create a random demo token locally, not in Git:

```bash
umask 077
secret_file=$(mktemp)
trap 'rm -f "$secret_file"' EXIT
openssl rand -hex 32 > "$secret_file"
az keyvault secret set --vault-name YOUR_VAULT --name demo-token --file "$secret_file" --output none
rm -f "$secret_file"
```

Create a separate WIF connection `ado-lab-secrets` and assign its identity Key Vault Secrets User on the lab vault (no broad Contributor role required for the data-plane read). Configure the connection and `lab-secrets` environment to allow only the optional secrets pipeline from protected main. Create `/azure-pipelines-secrets.yml` and set `LAB_VAULT` to the actual vault name. Run after approvals. It fetches only `demo-token`, maps it to a process environment variable, checks presence and never prints it. A Key Vault-linked variable group is an alternative if required; authorize it only to trusted deployment jobs. Never pass secrets to PR CI. For private vaults use a network-connected trusted agent; do not relax firewall rules for convenience. The lab vault uses a public endpoint with RBAC, not anonymous access. Rotate/delete the demo secret after testing.

### Test Plans

Create an acceptance plan in Azure Test Plans, if licensed. Add a suite and link cases to actual user stories. Execute and record real results, not pre-filled passes:

| Case | Expected result |
|---|---|
| TC01 | Required UI assets and all six sections load |
| TC02 | Health endpoint reports the deployed commit |
| TC03 | Missing page blocks PR build validation |
| TC04 | Production waits for independent approval |
| TC05 | Failed local release restores prior version |
| TC06 | Key Vault secret is retrieved without printing value |
| TC07 | Staging and production report the same approved commit |
| TC08 | Telemetry appears after optional instrumentation |
| TC09 | All pending controls return HOLD |
| TC10 | Mandatory failure blocks readiness even at a high score |
| TC11 | Valid assessment and commit comparison export correctly |
| TC12 | Draft persists in the same browser; reset clears it |

JUnit is published to pipeline Tests. Link or associate automated results with Test Plans separately; publishing JUnit alone does not populate a manual test plan. Capture sanitized screenshots of real results.

### Application Insights / OpenTelemetry (optional)

The Bicep template creates workspace-based Application Insights. The default `enableTelemetry=false` avoids a missing SDK. To activate instrumentation, create a feature branch, review the current official SDK and install an exact supported version, then commit package.json and package-lock.json (never node_modules):

```bash
cd app
npm install --save-exact @azure/monitor-opentelemetry
cd ..
node --test tests/app.test.cjs
```

Review the lockfile, licenses and Trivy results. `telemetry.cjs` preloads the SDK before the HTTP server only when `APPLICATIONINSIGHTS_CONNECTION_STRING` exists. CI packages the installed production dependencies; verify the exact dependency set works on Linux x86_64 and Node 24 (including any required install scripts; the default CI intentionally uses --ignore-scripts). Do not enable telemetry until that test succeeds. Queue CD with `enableTelemetry=true` after review; Bicep injects the connection string into the cloud app settings. Local VMs do not receive that setting by default. No connection string is committed. Configure sampling, privacy, access and cost limits. Use Azure Monitor > Application Insights > Live Metrics / Logs and send test requests. Create an availability test and alert action group in the portal if desired (costs may apply). Verify requests, response times and failures actually appear. The SDK installation, ingestion and alert tests have not been executed in this preparation environment.

## Troubleshooting and cleanup

- CI blocked: inspect JUnit, Nginx syntax, Bicep compiler or private scanner output. Verify approved digest and scanner database access.
- Agent offline: check agent service logs, outbound HTTPS, permissions and supported agent runtime. Do not reuse a registration token.
- Deployment fails: verify manifest, user service status, Nginx logs, SELinux audit logs, and expected commit. Do not force an approval bypass.
- Azure deployment fails: inspect the resource group's deployment operations, runtime availability, quota, WIF scope and CLI error. Avoid printing app settings or secret values.
- Cost control: delete only the dedicated lab resource group after confirming its contents and retaining required evidence. Use `az group delete -n YOUR_LAB_RG` interactively after review. Key Vault purge protection retains the soft-deleted vault until its retention period expires. Remove lab agents from environments, uninstall their services using official agent instructions, and destroy disposable VMs. Remove service connections, temporary roles, demo secret and any registration tokens. No automated destructive cleanup is supplied.

## Evidence to publish

Publish sanitized CI test results, blocked PR, approval history, artifact checksum and commit, successful staging/production health checks, Bicep what-if, Key Vault retrieval status and telemetry screenshots only after the corresponding tests pass. Never show account/subscription IDs, access tokens, secret values, internal hosts or live IPs. Replace the original downloadable blog PDF with a reviewed sanitized edition before linking it publicly. This repository supplies the full updated Markdown guide; the original PDF is not included.
