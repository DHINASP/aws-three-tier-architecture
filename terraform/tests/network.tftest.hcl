mock_provider "aws" {
  mock_data "aws_availability_zones" {
    override_during = plan

    defaults = {
      names = ["ap-south-1a", "ap-south-1b"]
    }
  }
}

run "verify_network_architecture" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.0.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "Two public subnets are required."
  }

  assert {
    condition     = length(aws_subnet.application) == 2
    error_message = "Two application subnets are required."
  }

  assert {
    condition     = length(aws_subnet.database) == 2
    error_message = "Two database subnets are required."
  }

  assert {
    condition = alltrue([
      for subnet in aws_subnet.application :
      subnet.map_public_ip_on_launch == false
    ])
    error_message = "Application subnets must remain private."
  }

  assert {
    condition = alltrue([
      for subnet in aws_subnet.database :
      subnet.map_public_ip_on_launch == false
    ])
    error_message = "Database subnets must remain private."
  }
}

run "verify_cost_protection" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.main) == 0
    error_message = "NAT Gateways must be disabled by default."
  }

  assert {
    condition     = length(aws_eip.nat) == 0
    error_message = "Elastic IPs must be disabled by default."
  }

  assert {
    condition     = length(aws_db_instance.main) == 0
    error_message = "RDS must be disabled by default."
  }

  assert {
    condition     = length(aws_lb.main) == 0
    error_message = "Load Balancer must be disabled by default."
  }

  assert {
    condition     = length(aws_autoscaling_group.application) == 0
    error_message = "Auto Scaling must be disabled by default."
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.healthy_hosts) == 0
    error_message = "Monitoring must be disabled by default."
  }
}