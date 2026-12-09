# Intentionally weak baseline settings for A4 Checkov assessment.
resource "aws_instance" "libra" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.libra_web.id]
  associate_public_ip_address = true
  monitoring                  = false

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = false
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }

  tags = {
    Name = "libra-server"
  }
}
