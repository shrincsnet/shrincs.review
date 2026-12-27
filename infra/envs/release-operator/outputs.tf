output "instance_id" {
  description = "Dedicated release-operator EC2 instance ID (use as ADMIN_INSTANCE in ~/.config/shrincs-release.env)."
  value       = aws_instance.operator.id
}

output "iam_role_arn" {
  description = "Minimal IAM role ARN attached to the release-operator EC2 (SSM Session Manager only)."
  value       = aws_iam_role.operator.arn
}

output "vpc_id" {
  description = "Isolated VPC ID for the release-operator host."
  value       = aws_vpc.operator.id
}

output "security_group_id" {
  description = "Zero-ingress security group ID for the release-operator host."
  value       = aws_security_group.operator.id
}

output "ssm_session_command" {
  description = "Connect to the release-operator host via AWS SSM Session Manager (after AWS SSO MFA login)."
  value       = "aws ssm start-session --target ${aws_instance.operator.id} --region ${var.region}"
}

output "start_command" {
  description = "Start the stopped release-operator EC2 before a release."
  value       = "aws ec2 start-instances --instance-ids ${aws_instance.operator.id} --region ${var.region}"
}

output "stop_command" {
  description = "Stop the release-operator EC2 after a release to save compute cost."
  value       = "aws ec2 stop-instances --instance-ids ${aws_instance.operator.id} --region ${var.region}"
}
