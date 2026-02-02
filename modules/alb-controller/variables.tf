variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "aws_region" {
  description = "AWS region where the cluster resides"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC associated with the cluster"
  type        = string
}

variable "oidc_provider" {
  description = "OIDC provider ID (without https) for the cluster"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider for the cluster"
  type        = string
}

variable "namespace" {
  description = "Namespace where the AWS Load Balancer Controller will run"
  type        = string
  default     = "kube-system"
}

variable "service_account_name" {
  description = "Service account name for the AWS Load Balancer Controller"
  type        = string
  default     = "aws-load-balancer-controller"
}

variable "chart_version" {
  description = "Helm chart version for the AWS Load Balancer Controller"
  type        = string
  default     = "1.7.3"
}
