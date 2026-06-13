aws_region               = "us-east-1"
environment              = "production"
vpc_cidr                 = "10.0.0.0/16"
availability_zones       = ["us-east-1a", "us-east-1b"]
public_subnet_cidrs      = ["10.0.1.0/24", "10.0.2.0/24"]
private_app_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
private_db_subnet_cidrs  = ["10.0.20.0/24", "10.0.21.0/24"]

# To restrict SSH access to the Bastion host, replace 0.0.0.0/0 with your public IP (e.g. "203.0.113.5/32")
bastion_allowed_cidr     = "0.0.0.0/0"
bastion_instance_type    = "t2.micro"
app_instance_type        = "t2.micro"

# Set to true to use a single NAT Gateway (recommended for dev/testing to save costs)
# Set to false to create one NAT Gateway per Availability Zone (production HA configuration)
single_nat_gateway       = true

app_asg_min_size         = 2
app_asg_max_size         = 4
app_asg_desired_capacity = 2
