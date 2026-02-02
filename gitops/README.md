# GitOps Manifests

This folder contains the canonical Kubernetes manifests that Argo CD watches and applies.

- `hello-world/` – Kustomize base for the sample application.
  - `deployment.yaml` – runs the Flask app container image built by the GitHub workflow.
  - `service.yaml` – exposes the Deployment internally on port 80.
  - `ingress.yaml` – internet-facing ALB ingress handled by the AWS Load Balancer Controller.
  - `kustomization.yaml` – ties the resources together.

Argo CD, installed by the Terraform stack, tracks `gitops/hello-world` in this repository (or whichever repo/path you configure in `modules/gitops`). Commit changes here to roll out updates automatically.
