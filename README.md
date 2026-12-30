# Golden images: Packer + Azure Compute Gallery

Automatic build, hardening (CIS Level 1), verification and publishing of versioned Ubuntu 24.04 LTS images to Azure Compute Gallery.

University project for the course *Bezpieczeństwo rozwiązań chmurowych* (cloud security).

## Goals

1. Pipeline (GitHub Actions) builds an image on repo changes and weekly.
2. CIS Level 1 hardening as code (Ansible), measured with OpenSCAP before/after.
3. Quality gate: an image is published only after tests (Goss/InSpec) and a vulnerability scan (Trivy) pass.
4. Secure versioning and distribution: SemVer, `dev`/`prod` channels, rollback, OIDC (no static secrets), SBOM.

## Layout

| Path | Purpose |
|---|---|
| `infra/` | Terraform: resource groups, Compute Gallery, image definition, OIDC identity |
| `packer/` | Packer HCL2 templates |
| `ansible/` | Roles: updates, CIS L1 hardening |
| `tests/` | Image verification tests |
| `.github/workflows/` | CI/CD pipelines |
| `docs/` | Documentation, diagrams, threat model |

## Environment

- Cloud: Azure, region `spaincentral`
- Base image: Canonical Ubuntu 24.04 LTS (Gen2)
- Tools: Packer, Ansible, Terraform, GitHub Actions, OpenSCAP, Trivy, Syft

## Security note

No real secrets are stored in this repository. Authentication uses `az login` locally and OIDC federation in CI.

## Status

Work in progress: step 0 (project setup).
