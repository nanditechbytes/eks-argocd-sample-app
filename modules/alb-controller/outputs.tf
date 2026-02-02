output "iam_role_arn" {
  description = "IAM role ARN associated with the AWS Load Balancer Controller"
  value       = aws_iam_role.controller.arn
}
