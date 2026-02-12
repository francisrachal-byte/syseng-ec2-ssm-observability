# syseng-ec2-ssm-observability

Production-style Systems Engineer / CloudOps Terraform stack:
- ALB + Auto Scaling Group (Nginx)
- No inbound SSH (SSM-managed instances)
- CloudWatch Agent for instance metrics and Nginx logs
- CloudWatch dashboard + ALB 5XX alarm
- ALB access logs delivered to S3 with lifecycle retention

## Architecture
Internet -> ALB (HTTP :80) -> Target Group -> ASG (EC2 instances)

Observability:
- CloudWatch Logs (Nginx access/error logs)
- CWAgent metrics (CPU/memory)
- CloudWatch dashboard and ALB 5XX alarm
- ALB access logs in S3

Access:
- AWS Systems Manager Session Manager (no inbound SSH required)

## Prerequisites
- Terraform `>= 1.5.0`
- AWS credentials configured for the target account
- IAM permissions to create EC2/ASG/ALB/IAM/CloudWatch/S3 resources
- Default VPC and default subnets available in the selected region

## Deploy
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

## Verify
1. Check Terraform outputs:
```bash
terraform output
```

2. Open the ALB DNS name in a browser:
```bash
terraform output -raw alb_dns_name
```
Expected: Nginx page such as `OK - served by ASG instance ...`.

3. Verify EC2 instances are SSM managed:
- AWS Console -> Systems Manager -> Fleet Manager / Session Manager

4. Verify observability:
- CloudWatch Logs: log group from `terraform output -raw log_group`
- CloudWatch Dashboard: `${name}-dashboard`
- CloudWatch Alarms: `${name}-alb-5xx`

5. Verify ALB access logs:
- S3 bucket from `terraform output -raw alb_logs_bucket`
- Objects appear under `alb/AWSLogs/<account-id>/...`

## Destroy
```bash
terraform destroy
```

Notes:
- This stack intentionally supports tear-down when not in use to reduce cost.
- The ALB logs bucket uses `force_destroy = true`, so log objects are removed at destroy time.
