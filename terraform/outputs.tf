output "alb_dns_name" {
  value = aws_lb.this.dns_name
}

output "log_group" {
  value = aws_cloudwatch_log_group.nginx.name
}

output "asg_name" {
  value = aws_autoscaling_group.asg.name
}
output "alb_logs_bucket" {
  value = aws_s3_bucket.alb_logs.bucket
}
