resource "aws_s3_bucket" "libra_documents" {
  bucket = var.bucket_name

  tags = {
    Name = "libra-documents"
  }
}

# Intentionally disables bucket-level public access protections for A4 Checkov assessment.
resource "aws_s3_bucket_public_access_block" "libra" {
  bucket = aws_s3_bucket.libra_documents.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
