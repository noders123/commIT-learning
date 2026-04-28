# RDS requires a subnet group spanning at least 2 AZs
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  tags = { Name = "${var.project_name}-db-subnet-group" }
}

resource "aws_db_instance" "main" {
  identifier     = "${var.project_name}-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro" # free tier eligible

  allocated_storage = 20    # free tier max is 20 GB
  storage_type      = "gp2"

  db_name  = "obslab"
  username = "admin"
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  # Push error and slow-query logs to CloudWatch Logs
  enabled_cloudwatch_logs_exports = ["error", "slowquery"]

  # Keep costs at zero
  multi_az                = false
  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false

  # Uncomment to enable Enhanced Monitoring (costs ~$0.01/hr extra)
  # monitoring_interval = 60
  # monitoring_role_arn = aws_iam_role.rds_enhanced_monitoring.arn

  tags = { Name = "${var.project_name}-db" }
}
