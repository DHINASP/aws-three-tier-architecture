# EC2 IAM Role
resource "aws_iam_role" "ec2" {
  count = var.enable_compute ? 1 : 0

  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

# Systems Manager access
resource "aws_iam_role_policy_attachment" "ssm" {
  count = var.enable_compute ? 1 : 0

  role       = aws_iam_role.ec2[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# EC2 Instance Profile
resource "aws_iam_instance_profile" "ec2" {
  count = var.enable_compute ? 1 : 0

  name = "${var.project_name}-instance-profile"
  role = aws_iam_role.ec2[0].name
}
# Allow EC2 to retrieve the RDS database secret
resource "aws_iam_role_policy" "database_secret" {
  count = var.enable_compute && var.enable_rds ? 1 : 0

  name = "${var.project_name}-database-secret"
  role = aws_iam_role.ec2[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = aws_db_instance.main[0].master_user_secret[0].secret_arn
    }]
  })
}