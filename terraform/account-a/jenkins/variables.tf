variable "my_ip_cidr" {
  description = "Your public IP address with /32"
  type        = string
}

variable "instance_type" {
  description = "Jenkins EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "instance_profile_name" {
  description = "Existing AWS instance profile for Jenkins"
  type        = string
  default     = "LabInstanceProfile"
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
  default     = "vockey"
}
