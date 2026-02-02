# Infrastructure

The `infra/` directory holds all Terraform code for provisioning the platform:

- `modules/` (sibling directory) – reusable building blocks: `platform`, `gitops`, `alb-controller`, plus the vendored `terraform-aws-eks`.
- `environments/` – per-environment stacks (`dev/`, copy to `stage/`, `prod/`, etc.) that wire the modules together and configure providers/backends. Each environment directory is a standalone Terraform project, so run `terraform init/plan/apply` from there.
- (Optional) Add remote backend configuration or additional module compositions inside each environment folder to suit your promotion workflow.

Use the GitHub workflow (`infra-terraform.yaml`) to automate plan/apply runs against these environment directories.
