variable "ami_id" {
  description = "Valid Linux AMI ID in the selected AWS region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for Libra documents"
  type        = string
}

variable "admin_cidr" {
  description = "Trusted administrator CIDR block for SSH access"
  type        = string
  default     = "203.0.113.10/32"
}
