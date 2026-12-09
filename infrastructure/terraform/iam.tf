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

# Intentionally overprivileged IAM policy for A4 Checkov static analysis only.
resource "aws_iam_role_policy" "libra" {
  name = "libra-insecure-policy"
  role = aws_iam_role.libra.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "*"
      Resource = "*"
    }]
  })
}
