variable "cluster_name" {
  description = "Name for the EKS cluster and related resources"
  type        = string
}

variable "cluster_version" {
  description = "Desired Kubernetes control plane version"
  type        = string
  default     = "1.30"
}

variable "vpc_cidr" {
  description = "Primary CIDR block for the EKS VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for the public subnets used by the VPC module"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for the private subnets used by the VPC module"
  type        = list(string)
}

variable "tags" {
  description = "Common tags applied to all created resources"
  type        = map(string)
  default     = {}
}

variable "node_instance_types" {
  description = "List of EC2 instance types for the default managed node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_min_size" {
  description = "Minimum number of nodes in the default managed node group"
  type        = number
  default     = 2
}

variable "node_desired_size" {
  description = "Desired number of nodes in the default managed node group"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of nodes in the default managed node group"
  type        = number
  default     = 4
}

variable "ecr_repository_name" {
  description = "Name of the ECR repository that stores the hello world container image"
  type        = string
  default     = "hello-world"
}

variable "ecr_scan_on_push" {
  description = "Enable vulnerability scanning on image push"
  type        = bool
  default     = true
}

variable "ecr_image_tag_mutability" {
  description = "Configure image tag mutability for the ECR repository (`MUTABLE` or `IMMUTABLE`)"
  type        = string
  default     = "MUTABLE"
}
