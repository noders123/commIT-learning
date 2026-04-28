# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

A Terraform lab for learning AWS monitoring and observability. It provisions a minimal, free-tier-friendly environment: one EC2 instance with the CloudWatch agent, one RDS MySQL instance, CloudWatch alarms, and a pre-built dashboard.

## Terraform commands

```bash
cd terraform

# First-time setup
cp terraform.tfvars.example terraform.tfvars  # then edit with your IP and DB password
terraform init

# Normal workflow
terraform plan
terraform apply
terraform destroy   # when done — RDS and EC2 cost money while running
```

## Architecture

```
VPC (10.0.0.0/16)
 ├── public subnet  (10.0.1.0/24, us-east-1a)  — EC2 t2.micro (nginx + CW agent)
 ├── private subnet (10.0.2.0/24, us-east-1a)  ─┐
 └── private subnet (10.0.3.0/24, us-east-1b)  ─┴─ RDS db.t3.micro (MySQL 8.0)
```

Security groups restrict all ingress to your IP only. RDS is unreachable from the internet; only the EC2 security group can reach port 3306.

The EC2 instance profile has `CloudWatchAgentServerPolicy` (push custom metrics/logs) and `AmazonSSMManagedInstanceCore` (SSM Session Manager shell access without an SSH key).

## What gets deployed

| Resource | Free-tier notes |
|---|---|
| EC2 t2.micro | 750 hrs/mo free for 12 months |
| RDS db.t3.micro MySQL 8.0 | 750 hrs/mo, 20 GB free for 12 months |
| CloudWatch alarms (5) | First 10 alarms free |
| CloudWatch custom metrics (mem, disk via CW agent) | First 10 custom metrics free |
| CloudWatch log groups (nginx access + error) | 5 GB ingestion free/mo |
| CloudWatch dashboard | First 3 dashboards free |

## Key observability pieces to explore

- **Custom metrics**: memory and disk come from the CloudWatch agent (namespace `ObsLab/EC2`), not from the default EC2 namespace — this is a common gotcha.
- **Log metric filter**: `cloudwatch.tf` creates a filter on the nginx access log that counts 5xx responses into `ObsLab/Nginx/Nginx5xxCount`.
- **Alarm status widget**: the dashboard has an alarm summary panel showing all 5 alarms at a glance.
- **Stress testing**: once connected via SSM, run `stress-ng --cpu 1 --timeout 300` to trigger the CPU alarm within a few minutes.

## Connecting to EC2

```bash
# SSM Session Manager (no key pair needed — recommended)
aws ssm start-session --target <instance_id> --region us-east-1

# Or SSH if you set key_pair_name in tfvars
ssh -i ~/.ssh/your-key.pem ec2-user@<ec2_public_ip>
```

Both the instance ID and a ready-to-run SSM command are printed by `terraform output`.
