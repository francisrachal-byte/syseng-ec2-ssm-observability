# syseng-ec2-ssm-observability

Production-style Systems Engineer / CloudOps project using Terraform:
- ALB + Auto Scaling Group (Nginx)
- No inbound SSH (SSM-managed instances)
- CloudWatch Agent for instance metrics + Nginx logs
- CloudWatch dashboard + ALB 5XX alarm
- ALB access logs delivered to S3 with lifecycle retention

## Architecture
Internet -> ALB (HTTP :80) -> Target Group -> ASG (EC2 instances)
Observability: CloudWatch Logs + CWAgent metrics + CloudWatch dashboard/alarms
Access: AWS Systems Manager Session Manager (no SSH)

## Deploy
```bash
cd terraform
terraform init
terraform plan
terraform apply

> Infrastructure is intentionally destroyed when not in use to minimize cost.
