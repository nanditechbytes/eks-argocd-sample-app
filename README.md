# EKS GitOps Platform

This repository wraps the `modules/terraform-aws-eks` module with a concrete Terraform configuration that:

- Creates the networking stack and an EKS cluster.
- Installs Argo CD through Terraform using the official Helm chart.
- Defines a GitOps application that syncs the manifests under `gitops/hello-world`.
- Deploys the AWS Load Balancer Controller so ALB/NLB ingresses can be managed via Kubernetes resources.
- Provisions an Amazon ECR repository for the sample app image.
- Ships a GitHub Actions workflow that builds the sample container image, pushes it to that ECR repository, and updates the GitOps manifests so Argo CD can deploy the new version automatically.

## Repository layout

- `modules/platform` – reusable Terraform module that creates the VPC, EKS cluster, and Amazon ECR repository.
- `modules/gitops` – reusable Terraform module that installs Argo CD and configures the hello-world GitOps application.
- `modules/alb-controller` – reusable Terraform module that creates the IAM role and Helm release for the AWS Load Balancer Controller.
- `infra/environments/<env>` – per-environment stack wiring the shared modules together. `dev/` is included; copy it to create `stage/`, `prod/`, etc.
- `gitops/hello-world/` – Kustomize-ready manifests for the sample workload that Argo CD continually reconciles.
- `sample-app/` – Minimal Flask application plus Dockerfile used by the CI pipeline.
- `.github/workflows/gitops-pipeline.yaml` – CI workflow that builds the sample container, pushes it to the Terraform-managed ECR repository, and commits updated manifests (the CD portion is handled by Argo CD).

## Prerequisites

- Terraform >= 1.6.
- AWS CLI + credentials with permissions to manage VPC, EKS, IAM, ECR, and related resources.
- kubectl for interacting with the cluster (optional but recommended).
- (Optional) Kustomize if you want to manipulate the manifests locally.

## Deploy the infrastructure

1. Pick or create an environment directory under `infra/environments`. To create a new higher environment, copy `infra/environments/dev` to (for example) `infra/environments/prod` and adjust the locals at the top of `main.tf` (cluster name, CIDRs, tags, GitOps repo, ECR name, etc.).

2. Initialize and apply Terraform from the environment directory:

   ```bash
   cd infra/environments/dev
   terraform init
   terraform apply
   ```

   The stack wires the shared modules together: it creates the VPC/EKS/ECR resources, installs the AWS Load Balancer Controller plus Argo CD via Helm, and (if `gitops_repo_url` is set) creates an Argo CD `Application` resource that points at `gitops/hello-world`.

3. Fetch kubeconfig credentials (per environment):

   ```bash
   aws eks update-kubeconfig --region <aws-region> --name <cluster_name>
   ```

4. (Optional) Access the Argo CD UI by port-forwarding or by using the created `LoadBalancer` service:

   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:80
   ```

   Retrieve the initial admin password:

   ```bash
   kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 --decode && echo
   ```

## GitOps application

The manifests under `gitops/hello-world` define a simple Deployment + Service that listens on port 8080 and exposes it inside the cluster. The Deployment image line is annotated with `# gitops-managed`, which the CI workflow rewrites each time a new container is built. The placeholder value (`000000000000.dkr.ecr.us-west-2.amazonaws.com/hello-world:latest`) should match the ECR repo/region you set in Terraform; the pipeline overwrites it with the exact image digest on every run.

Argo CD continuously reconciles this folder, using `https://github.com/ARAADIGIT/eks-platform.git` as the default Git source. Any commit to `gitops/hello-world` automatically rolls out via Argo CD without needing kubectl manually.

## CI/CD workflow

The workflow in `.github/workflows/gitops-pipeline.yaml` implements the CI portion (build + push + manifest update). CD is handled by Argo CD once the commit lands on `main`.

### Prerequisites

1. **Terraform outputs** – after `terraform apply` in the environment directory, grab the `ecr_repository_url` output (or update the workflow to point at the env-specific repository).
2. **GitHub OIDC IAM role** – create an IAM role that trusts `token.actions.githubusercontent.com` and allows pushing to ECR as well as committing back to the repo. Store its ARN in the repository secret `AWS_GITHUB_OIDC_ROLE_ARN`.
3. Keep the workflow `ECR_REPOSITORY` env in sync with `var.ecr_repository_name` (defaults to `hello-world`), and update `AWS_REGION` if you deploy outside `us-west-2`.

### Workflow steps

1. Triggered on pushes to `main` that modify either the workflow or anything under `sample-app/`, or manually via **Run workflow**.
2. Configures AWS credentials through the OIDC role and logs in to ECR.
3. Builds the Docker image from `sample-app/`, tags it with the commit SHA, and pushes it to ECR.
4. Updates `gitops/hello-world/deployment.yaml`, replacing the image line that ends with `# gitops-managed`.
5. Commits the manifest change back to `main`, which in turn signals Argo CD to perform the rollout.

This workflow, combined with Argo CD, creates the full CI/CD loop: code changes produce a new container, Git history updates the desired state, and Argo CD ensures the cluster matches that state.

### GitHub Terraform workflow

`.github/workflows/infra-terraform.yaml` provisions infrastructure from GitHub Actions. It runs `terraform plan` on pushes/PRs touching infra files and supports manual applies via **Run workflow**.

1. Configure `AWS_GITHUB_OIDC_ROLE_ARN` (same role used by the app workflow) with permissions to manage the EKS/VPC/ECR resources.
2. For normal pushes/PRs it plans against `infra/environments/dev`. When you trigger it manually you can choose any environment directory and whether to run `terraform apply`.
3. Plan artifacts are uploaded as `tfplan-<env>`; manual apply downloads and executes the saved plan.

## Next steps

- Wire the Terraform state to a remote backend (S3 + DynamoDB) for team use.
- Enable HTTPS ingress for Argo CD (`modules/gitops/helm/argocd-values.yaml`) or expose it via an ALB + ACM certificate.
- Add additional Argo CD Applications and Projects using the `modules/gitops/templates` pattern.
- Extend the GitHub workflow to run unit tests or SCA jobs before building the container image.
