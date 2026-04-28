# ── Log Groups ──────────────────────────────────────────────────────────────

resource "aws_cloudwatch_log_group" "nginx_access" {
  name              = "/obs-lab/nginx/access"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "nginx_error" {
  name              = "/obs-lab/nginx/error"
  retention_in_days = 7
}

# ── Metric Filters ───────────────────────────────────────────────────────────

# Counts each nginx 5xx response — a simple signal to practice alerting on
resource "aws_cloudwatch_log_metric_filter" "nginx_5xx" {
  name           = "${var.project_name}-nginx-5xx"
  log_group_name = aws_cloudwatch_log_group.nginx_access.name

  # Combined Log Format: ip - user [timestamp] "request" STATUS size
  pattern = "[ip, id, user, timestamp, request, status=5*, size]"

  metric_transformation {
    name      = "Nginx5xxCount"
    namespace = "ObsLab/Nginx"
    value     = "1"
    default_value = "0"
  }
}

# ── Alarms ───────────────────────────────────────────────────────────────────

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_high" {
  alarm_name          = "${var.project_name}-ec2-cpu-high"
  alarm_description   = "EC2 CPU > 80% for 4 consecutive minutes — try: stress-ng --cpu 1 --timeout 300"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  period              = 120
  statistic           = "Average"
  threshold           = 80
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"

  dimensions = {
    InstanceId = aws_instance.web.id
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_memory_high" {
  alarm_name          = "${var.project_name}-ec2-memory-high"
  alarm_description   = "EC2 memory > 85% (custom metric from CloudWatch agent)"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  period              = 120
  statistic           = "Average"
  threshold           = 85
  namespace           = "ObsLab/EC2"
  metric_name         = "mem_used_percent"

  dimensions = {
    InstanceId = aws_instance.web.id
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name          = "${var.project_name}-rds-cpu-high"
  alarm_description   = "RDS CPU > 80%"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  period              = 120
  statistic           = "Average"
  threshold           = 80
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_storage_low" {
  alarm_name          = "${var.project_name}-rds-storage-low"
  alarm_description   = "RDS free storage < 2 GB"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  period              = 300
  statistic           = "Average"
  threshold           = 2147483648 # 2 GB in bytes
  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name          = "${var.project_name}-rds-connections-high"
  alarm_description   = "RDS database connections > 20"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  period              = 60
  statistic           = "Average"
  threshold           = 20
  namespace           = "AWS/RDS"
  metric_name         = "DatabaseConnections"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
}

# ── Dashboard ─────────────────────────────────────────────────────────────────

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0; y = 0; width = 12; height = 6
        properties = {
          title  = "EC2 — CPU Utilization"
          period = 60
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.web.id]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12; y = 0; width = 12; height = 6
        properties = {
          title  = "EC2 — Memory & Disk (CloudWatch Agent)"
          period = 60
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            ["ObsLab/EC2", "mem_used_percent", "InstanceId", aws_instance.web.id],
            ["ObsLab/EC2", "disk_used_percent", "InstanceId", aws_instance.web.id, { label = "disk /" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0; y = 6; width = 12; height = 6
        properties = {
          title  = "RDS — CPU & Connections"
          period = 60
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_db_instance.main.identifier],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", aws_db_instance.main.identifier, { yAxis = "right" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12; y = 6; width = 12; height = 6
        properties = {
          title  = "RDS — Free Storage Space"
          period = 300
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", aws_db_instance.main.identifier]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0; y = 12; width = 12; height = 6
        properties = {
          title  = "Nginx — 5xx Error Rate"
          period = 60
          stat   = "Sum"
          view   = "timeSeries"
          metrics = [
            ["ObsLab/Nginx", "Nginx5xxCount"]
          ]
        }
      },
      {
        type   = "alarm"
        x      = 12; y = 12; width = 12; height = 6
        properties = {
          title = "Alarm Status"
          alarms = [
            aws_cloudwatch_metric_alarm.ec2_cpu_high.arn,
            aws_cloudwatch_metric_alarm.ec2_memory_high.arn,
            aws_cloudwatch_metric_alarm.rds_cpu_high.arn,
            aws_cloudwatch_metric_alarm.rds_storage_low.arn,
            aws_cloudwatch_metric_alarm.rds_connections_high.arn,
          ]
        }
      }
    ]
  })
}
