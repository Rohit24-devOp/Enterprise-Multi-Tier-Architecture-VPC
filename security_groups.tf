# 1. Application Load Balancer (ALB) Security Group
resource "aws_security_group" "alb" {
  name        = "${var.environment}-alb-sg"
  description = "Security Group for the public Application Load Balancer."
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow inbound HTTP traffic from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow inbound HTTPS traffic from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description     = "Allow HTTP egress to Application instances"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "${var.environment}-alb-sg"
  }
}

# 2. Bastion Host Security Group
resource "aws_security_group" "bastion" {
  name        = "${var.environment}-bastion-sg"
  description = "Security Group for the Bastion Host."
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH from allowed CIDR block"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.bastion_allowed_cidr]
  }

  egress {
    description     = "Allow SSH egress to Application instances"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "${var.environment}-bastion-sg"
  }
}

# 3. Application Instances Security Group
resource "aws_security_group" "app" {
  name        = "${var.environment}-app-sg"
  description = "Security Group for the Application Instances."
  vpc_id      = aws_vpc.main.id

  # Note: To avoid circular dependencies, rules will be linked to ALB and Bastion SGs.
  # Terraform can resolve references to other security groups as long as resources are created cleanly.
  tags = {
    Name = "${var.environment}-app-sg"
  }
}

# Ingress Rules for App instances (separated or inline if no dependency cycles occur)
resource "aws_security_group_rule" "app_allow_http_from_alb" {
  type                     = "ingress"
  description              = "Allow HTTP traffic from ALB"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.app.id
  source_security_group_id = aws_security_group.alb.id
}

resource "aws_security_group_rule" "app_allow_ssh_from_bastion" {
  type                     = "ingress"
  description              = "Allow SSH traffic from Bastion"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  security_group_id        = aws_security_group.app.id
  source_security_group_id = aws_security_group.bastion.id
}

resource "aws_security_group_rule" "app_allow_egress_internet" {
  type              = "egress"
  description       = "Allow outbound traffic to the Internet for packages, SSM, and CloudWatch agent"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.app.id
  cidr_blocks       = ["0.0.0.0/0"]
}

# 4. Database Instances Security Group
resource "aws_security_group" "db" {
  name        = "${var.environment}-db-sg"
  description = "Security Group for Database instances."
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow MySQL/Aurora traffic from App Tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  ingress {
    description     = "Allow PostgreSQL traffic from App Tier"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  # Strictly isolated database. No egress rule is provisioned by default (Closed-loop design).
  tags = {
    Name = "${var.environment}-db-sg"
  }
}
