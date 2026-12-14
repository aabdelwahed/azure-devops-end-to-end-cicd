# Publish the clean repository

Create a new private empty repository `azure-devops-end-to-end-cicd` in your GitHub account. Do not add a starter README, license or .gitignore. If you already published the earlier sample, do not force-push or overwrite it; review the replacement in a new branch or repository first.

Extract the full package into a new directory, separate from any earlier checkout. Run the following from its repository root as your normal user:

```bash
git init -b main
git config user.name 'YOUR_NAME'
git config user.email 'YOUR_GITHUB_NOREPLY_EMAIL'
git remote add origin git@github.com:YOUR_GITHUB_USER/azure-devops-end-to-end-cicd.git
git ls-remote --heads --tags origin
```

Replace placeholders. The last command must succeed and return no refs for a new repository. Use your existing authorized SSH key. Review the files and run a dedicated secret scan before committing. For example, on a Linux Docker host with SELinux:

```bash
sudo docker pull ghcr.io/gitleaks/gitleaks:latest
sudo docker run --rm --network none -v "$PWD:/repo:ro,Z" \
  ghcr.io/gitleaks/gitleaks:latest dir /repo --redact
```

For repeatable scanning, use a reviewed scanner digest instead of latest. Resolve all findings; do not publish original PDFs, screenshots, credentials or local assessment exports. Stage and review:

```bash
git add .
git diff --cached --stat
git ls-files
git commit -m 'ReleaseGuard v1.0 - Azure DevOps end-to-end CI/CD'
git tag -a v1.0 -m 'ReleaseGuard v1.0'
git push --atomic -u origin main v1.0
git status
git ls-remote --heads --tags origin
```

Publish a GitHub pre-release until cloud validation completes. Suggested description: Secure application delivery with Azure Pipelines, Bicep, Trivy, WIF, Key Vault, approval gates and ReleaseGuard readiness assessment. Topics: azure-devops, azure-pipelines, cicd, devsecops, bicep, infrastructure-as-code, nodejs, linux, nginx, trivy, release-management, azure.

Make the repository public only after the security review. Do not link the original blog PDF until it has been sanitized. No license is selected; choose one explicitly before offering reuse rights. Follow LAB-GUIDE.md for the actual Azure DevOps execution. Keep your existing infrastructure monitoring server untouched.
