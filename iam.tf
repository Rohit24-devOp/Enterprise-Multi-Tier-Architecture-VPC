# 1. IAM Role for Application Instances
resource "aws_iam_role" "app_role" {
  name = "${var.environment}-app-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.environment}-app-ec2-role"
  }
}

# 2. Attach Policies to the IAM Role
# Allow Systems Manager (SSM) management (allows secure SSH-less console access)
resource "aws_iam_role_policy_attachment" "app_ssm" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Allow CloudWatch Agent to upload system metrics and logs
resource "aws_iam_role_policy_attachment" "app_cloudwatch" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# 3. Create Instance Profile to be attached to EC2 instances
resource "aws_iam_instance_profile" "app_profile" {
  name = "${var.environment}-app-ec2-profile"
  role = aws_iam_role.app_role.name
}
