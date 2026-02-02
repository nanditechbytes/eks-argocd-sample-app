# Environment Stacks

Each directory underneath `infra/environments` represents a full Terraform stack that wires the shared modules together with environment-specific settings.

- `dev/` – default development stack. Copy this directory to create `stage/`, `prod/`, etc., and then tweak the locals at the top of `main.tf` for the new environment (cluster name, CIDR ranges, tags, git repository, etc.).

From an environment directory you can run Terraform commands as usual:

```bash
cd infra/environments/dev
terraform init
terraform apply
```

If you introduce a remote backend (S3/DynamoDB) configure it inside the environment folder so that each environment can manage its own state.
