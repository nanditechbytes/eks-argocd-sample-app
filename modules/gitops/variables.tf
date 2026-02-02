variable "argocd_namespace" {
  description = "Namespace where Argo CD will be installed"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "Version of the Argo CD Helm chart to deploy"
  type        = string
  default     = "6.7.17"
}

variable "gitops_repo_url" {
  description = "Git repository URL that Argo CD will watch for application manifests"
  type        = string
  default     = "https://github.com/ARAADIGIT/eks-platform.git"
}

variable "gitops_repo_revision" {
  description = "Git revision (branch, tag, or commit) that Argo CD should track"
  type        = string
  default     = "main"
}

variable "gitops_app_path" {
  description = "Relative path inside the Git repository that contains the hello world manifests"
  type        = string
  default     = "gitops/hello-world"
}

variable "hello_world_namespace" {
  description = "Namespace where the hello world sample application will run"
  type        = string
  default     = "hello-world"
}
