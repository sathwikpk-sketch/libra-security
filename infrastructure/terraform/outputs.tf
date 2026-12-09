output "vpc_id" {
  value = aws_vpc.libra.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "instance_id" {
  value = aws_instance.libra.id
}

output "security_group_id" {
  value = aws_security_group.libra_web.id
}

output "storage_bucket" {
  value = aws_s3_bucket.libra_documents.id
}
