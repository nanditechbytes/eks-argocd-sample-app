output "cluster_name" {
  description = "Name of the provisioned EKS cluster"
  value       = module.platform.cluster_name
}

output "cluster_endpoint" {
  description = "EKS control plane endpoint"
  value       = module.platform.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data for the EKS cluster"
  value       = module.platform.cluster_certificate_authority_data
}

output "node_group_role_arn" {
  description = "IAM role used by the default managed node group"
  value       = module.platform.node_group_role_arn
}

output "ecr_repository_url" {
  description = "URI of the hello world ECR repository"
  value       = module.platform.ecr_repository_url
}
