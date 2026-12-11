# Remediated EC2 configuration for Libra
resource "aws_instance" "libra" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.libra_web.id]
  iam_instance_profile        = aws_iam_instance_profile.libra.name
  associate_public_ip_address = false
  ebs_optimized               = true
  monitoring                  = true

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "libra-server"
  }
}
