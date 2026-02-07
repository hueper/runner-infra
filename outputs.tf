output "instance_id" {
  description = "EC2 instance ID of the runner"
  value       = aws_instance.runner.id
}

output "ssm_connect_command" {
  description = "Connect to the runner via SSM Session Manager"
  value       = "aws ssm start-session --target ${aws_instance.runner.id} --region ${var.aws_region}"
}
