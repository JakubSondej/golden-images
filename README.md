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

## Running locally

Requires Azure CLI, Terraform and Packer. Run in PowerShell.

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
```

Infrastructure (gallery, image definition, resource groups):

```powershell
cd infra
terraform init
terraform plan -out tfplan
terraform apply tfplan
```

Image build (SSH to the temporary VM is allowed only from your public IP):

```powershell
cd ../packer
$ip = Invoke-RestMethod https://api.ipify.org
packer init .
packer validate -var "allowed_ip=$ip" .
packer build -var "allowed_ip=$ip" .
```

## Security note

No real secrets are stored in this repository. Authentication uses `az login` locally and OIDC federation in CI.

## Status

Work in progress: step 3 (CI pipeline, see [docs/pipeline.md](docs/pipeline.md)). CIS Level 1 compliance: 90.7% ([docs/hardening.md](docs/hardening.md)).
