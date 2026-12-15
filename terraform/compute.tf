# Discover Amazon Linux 2023 AMI
data "aws_ssm_parameter" "al2023" {
  count = var.enable_compute ? 1 : 0

  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# EC2 Launch Template
resource "aws_launch_template" "application" {
  count = var.enable_compute ? 1 : 0

  name_prefix   = "${var.project_name}-lt-"
  image_id      = nonsensitive(data.aws_ssm_parameter.al2023[0].value)
  instance_type = "t3.micro"
  user_data = base64encode(replace(
    templatefile("${path.module}/user-data.sh", {
      app_py        = filebase64("${path.module}/../application/app.py")
      requirements  = filebase64("${path.module}/../application/requirements.txt")
      dockerfile    = filebase64("${path.module}/../application/Dockerfile")
      index_html    = filebase64("${path.module}/../application/templates/index.html")
      aws_region    = var.aws_region
      db_host       = try(aws_db_instance.main[0].address, "")
      db_secret_arn = try(aws_db_instance.main[0].master_user_secret[0].secret_arn, "")
    }),
    "\r\n", "\n"
  ))

  lifecycle {
    precondition {
      condition     = var.enable_nat_gateway && var.enable_rds
      error_message = "Compute deployment requires NAT Gateways and RDS."
    }
  }

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2[0].name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.application.id]
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 10
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.project_name}-app-server"
    }
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "application" {
  count = var.enable_compute ? 1 : 0

  name                = "${var.project_name}-asg"
  min_size            = 2
  desired_capacity    = 2
  max_size            = 4
  vpc_zone_identifier = aws_subnet.application[*].id

  target_group_arns         = [aws_lb_target_group.application[0].arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.application[0].id
    version = aws_launch_template.application[0].latest_version
  }

  depends_on = [
    aws_lb_listener.http,
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy.database_secret,
    aws_route.application_nat
  ]
}

# CPU-based Auto Scaling Policy
resource "aws_autoscaling_policy" "cpu" {
  count = var.enable_compute ? 1 : 0

  name                   = "${var.project_name}-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.application[0].name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60.0
  }
}