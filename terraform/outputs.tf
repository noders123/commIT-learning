output "ec2_public_ip" {
  description = "Public IP of the web EC2 instance"
  value       = aws_instance.web.public_ip
}

output "ec2_instance_id" {
  description = "Instance ID — use this to connect via SSM Session Manager"
  value       = aws_instance.web.id
}

output "rds_endpoint" {
  description = "RDS connection endpoint (host:port)"
  value       = aws_db_instance.main.endpoint
}

output "cloudwatch_dashboard_url" {
  description = "Direct link to the CloudWatch dashboard"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "ssm_connect_command" {
  description = "Command to open a shell on the EC2 instance via SSM (no SSH key needed)"
  value       = "aws ssm start-session --target ${aws_instance.web.id} --region ${var.aws_region}"
}
