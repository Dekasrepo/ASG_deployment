variable "aws_region" {
  description = "AWS region for the deployment."
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Short lowercase prefix used to name AWS resources."
  type        = string
  default     = "ha-webapp"

  validation {
    condition     = can(regex("^[a-z0-9-]{1,20}$", var.project_name))
    error_message = "project_name must be 1-20 characters and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "vpc_cidr" {
  description = "CIDR range for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Three public subnet CIDR ranges, one per available AZ."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "Provide exactly three public subnet CIDR ranges."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the Auto Scaling Group."
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Optional existing EC2 key pair name. Leave null when SSH access is not required."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_cidr_blocks" {
  description = "Optional CIDR allow-list for SSH. Leave empty to disable SSH ingress."
  type        = list(string)
  default     = []
}

variable "min_size" {
  description = "Minimum number of EC2 instances."
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of EC2 instances."
  type        = number
  default     = 3
}

variable "tags" {
  description = "Tags applied to supported AWS resources."
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
  }
}
