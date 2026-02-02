output "cluster_name" {
  description = "Name of the provisioned EKS cluster"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS control plane endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data for the EKS cluster"
  value       = module.eks.cluster_certificate_authority_data
}

output "node_group_role_arn" {
  description = "IAM role used by the default managed node group"
  value       = module.eks.eks_managed_node_groups["default"].iam_role_arn
}

output "ecr_repository_url" {
  description = "URI of the hello world ECR repository"
  value       = aws_ecr_repository.hello_world.repository_url
}

output "cluster_oidc_issuer_url" {
  description = "OIDC issuer URL for the EKS cluster"
  value       = module.eks.cluster_oidc_issuer_url
}

output "oidc_provider" {
  description = "OIDC provider ID associated with the cluster"
  value       = module.eks.oidc_provider
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider for the cluster"
  value       = module.eks.oidc_provider_arn
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs used by the cluster"
  value       = module.vpc.private_subnets
}
