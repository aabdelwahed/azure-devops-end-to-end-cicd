# Publication and lab security

This is a reconstructed full functional public lab. The original PDF is excluded. It contained example credential strings, environment-specific names, screenshots and instructions to store PATs in plaintext. Treat any example credential ever used in a real environment as exposed: revoke or rotate it, review access logs, remove unsafe public copies and clear plaintext credential stores. Do not reproduce the values in issues, commits or screenshots.

- Review every staged file and scan the directory before the first push. A clean scan does not prove absence of secrets.
- Use GitHub's noreply commit email if desired. Keep real cloud credentials, SSH keys, agent registration files and configuration outside the repository.
- Never register a self-hosted CI agent on a production server or allow untrusted public PRs on a privileged agent. Dedicated CI Docker access is root-equivalent. Deployment agents run as a non-root dedicated account without sudo or Docker.
- Configure protected branches, required review, branch control, resource authorization and approval checks in Azure DevOps before allowing deployment. Do not give all pipelines access to service connections or variable groups. Do not rely on YAML conditions alone.
- WIF removes long-lived Azure client secrets, but does not eliminate all tokens or identity risk. Use separate scoped secret-read and infrastructure identities. Protect the short-lived VM registration token.
- The lab's App Service endpoints are public HTTPS; the Key Vault endpoint is public with RBAC. Real environments need network isolation, private endpoints where appropriate, independent environments and hardened identities. A shared B1 plan is not HA.
- Trivy image digest must be reviewed; scanner databases must be reachable. Bicep is compiled before IaC scanning. No secret report is uploaded. Never disable verification to make a build green. A hash manifest checks artifact integrity, not independent signing or provenance.
- The optional telemetry SDK is not bundled or verified. Review dependency changes, configure data retention and avoid collecting sensitive user data.

ReleaseGuard is an advisory, unauthenticated demo. No secret or personal data belongs in browser drafts or reports. Its readiness score is not a pipeline approval. Public PR CI uses hosted agents with no secrets; optional self-hosted CI is trusted-only. See APPLICATION.md for boundaries.
