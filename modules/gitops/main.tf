locals {
  repository_url = trimspace(coalesce(var.gitops_repo_url, ""))
}

resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.argocd_namespace
    labels = {
      "app.kubernetes.io/name" = "argocd"
    }
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.argocd_chart_version

  values = [
    file("${path.module}/helm/argocd-values.yaml")
  ]

  timeout = 600
  wait    = true
  atomic  = true
}

resource "kubernetes_manifest" "hello_world_app" {
  count = local.repository_url == "" ? 0 : 1

  manifest = yamldecode(templatefile(
    "${path.module}/templates/hello-world-application.yaml.tftpl",
    {
      app_name       = "hello-world"
      app_namespace  = var.hello_world_namespace
      repo_url       = local.repository_url
      revision       = var.gitops_repo_revision
      path           = var.gitops_app_path
      argo_namespace = kubernetes_namespace.argocd.metadata[0].name
    }
  ))

  depends_on = [
    helm_release.argocd,
  ]
}
