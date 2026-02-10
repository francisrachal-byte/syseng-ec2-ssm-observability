# -----------------------------
# ALB Access Logs bucket (S3)
# -----------------------------

resource "random_id" "alb_logs_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "alb_logs" {
  bucket        = "${var.name}-alb-logs-${random_id.alb_logs_suffix.hex}"
  force_destroy = true
}

# ALB access logs require SSE-S3 (S3-managed keys), not KMS.
resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  bucket                  = aws_s3_bucket.alb_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Ownership controls prevent ACL-related delivery issues.
resource "aws_s3_bucket_ownership_controls" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Ensure ACL is set after ownership controls exist.
resource "aws_s3_bucket_acl" "alb_logs" {
  bucket     = aws_s3_bucket.alb_logs.id
  acl        = "private"
  depends_on = [aws_s3_bucket_ownership_controls.alb_logs]
}

resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  rule {
    id     = "expire-logs"
    status = "Enabled"
    expiration {
      days = 45
    }
  }
}

# Policy must include:
# - correct prefix (we use "alb")
# - correct AWSLogs/<account-id> path
# - recommended "logdelivery.elasticloadbalancing.amazonaws.com" principal
# - compatibility principal "logdelivery.elb.amazonaws.com" with bucket-owner-full-control condition
resource "aws_s3_bucket_policy" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # Allow ALB log delivery service to verify bucket ACL
      {
        Sid    = "AllowLogDeliveryAclCheck",
        Effect = "Allow",
        Principal = {
          Service = "logdelivery.elasticloadbalancing.amazonaws.com"
        },
        Action   = "s3:GetBucketAcl",
        Resource = aws_s3_bucket.alb_logs.arn
      },

      # Allow ALB log delivery service to write logs to the expected prefix/path
      {
        Sid    = "AllowLogDeliveryWrite",
        Effect = "Allow",
        Principal = {
          Service = "logdelivery.elasticloadbalancing.amazonaws.com"
        },
        Action   = "s3:PutObject",
        Resource = "${aws_s3_bucket.alb_logs.arn}/alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*",
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}
