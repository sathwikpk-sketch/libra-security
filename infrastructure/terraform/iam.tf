resource "aws_iam_role" "libra" {
  name = "libra-application-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "libra" {
  name = "libra-instance-profile"
  role = aws_iam_role.libra.name
}

# Least-privilege IAM policy scoped strictly to the Libra documents S3 bucket
resource "aws_iam_role_policy" "libra" {
  name = "libra-s3-least-privilege-policy"
  role = aws_iam_role.libra.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.libra_documents.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.libra_documents.arn}/*"
      }
    ]
  })
}
