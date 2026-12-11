data "aws_caller_identity" "current" {}

resource "aws_kms_key" "libra_s3" {
  description             = "KMS key for Libra S3 bucket and CloudWatch logs encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnableRootAccountPermissions"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "AllowCloudWatchLogs"
        Effect    = "Allow"
        Principal = { Service = "logs.ap-south-1.amazonaws.com" }
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "libra-s3-kms-key"
  }
}

resource "aws_s3_bucket" "libra_documents" {
  bucket = var.bucket_name

  tags = {
    Name = "libra-documents"
  }
}

resource "aws_s3_bucket_public_access_block" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.libra_s3.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_logging" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  target_bucket = aws_s3_bucket.libra_documents.id
  target_prefix = "access-logs/"
}

resource "aws_sns_topic" "libra_s3_events" {
  name              = "libra-s3-events"
  kms_master_key_id = aws_kms_key.libra_s3.arn
}

resource "aws_s3_bucket_notification" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  topic {
    topic_arn = aws_sns_topic.libra_s3_events.arn
    events    = ["s3:ObjectCreated:*"]
  }
}

resource "aws_iam_role" "libra_replication" {
  name = "libra-s3-replication-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_s3_bucket_replication_configuration" "libra" {
  depends_on = [aws_s3_bucket_versioning.libra]

  role   = aws_iam_role.libra_replication.arn
  bucket = aws_s3_bucket.libra_documents.id

  rule {
    id     = "replicate-all"
    status = "Enabled"

    destination {
      bucket        = "arn:aws:s3:::${var.bucket_name}-replica"
      storage_class = "STANDARD"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  rule {
    id     = "abort-incomplete-multipart-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
