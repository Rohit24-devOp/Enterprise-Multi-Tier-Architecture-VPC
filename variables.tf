variable "aws_region" {
  type        = string
  description = "The AWS Region to deploy the infrastructure in."
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  description = "Environment name used for tagging resources."
  default     = "production"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the main VPC."
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  type        = list(string)
  description = "List of availability zones to use."
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets."
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private application subnets."
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "private_db_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private database subnets."
  default     = ["10.0.20.0/24", "10.0.21.0/24"]
}

variable "bastion_allowed_cidr" {
  type        = string
  description = "CIDR block permitted to SSH into the Bastion Host. Default is set to allow SSM-based sessions, but for direct SSH, set this to your public IP (e.g. 203.0.113.5/32)."
  default     = "0.0.0.0/0"
}

variable "bastion_instance_type" {
  type        = string
  description = "Instance type for the Bastion Host."
  default     = "t2.micro"
}

variable "app_instance_type" {
  type        = string
  description = "Instance type for the application servers."
  default     = "t2.micro"
}

variable "single_nat_gateway" {
  type        = bool
  description = "Flag to determine if a single NAT Gateway should be shared across AZs (cost-saving) or a dedicated NAT Gateway per AZ (high availability)."
  default     = true
}

variable "app_asg_min_size" {
  type        = number
  description = "Minimum size of the Auto Scaling Group."
  default     = 2
}

variable "app_asg_max_size" {
  type        = number
  description = "Maximum size of the Auto Scaling Group."
  default     = 4
}

variable "app_asg_desired_capacity" {
  type        = number
  description = "Desired capacity of the Auto Scaling Group."
  default     = 2
}
