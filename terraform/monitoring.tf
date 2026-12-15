# SNS Notification Topic
resource "aws_sns_topic" "alerts" {
  count = var.enable_monitoring && var.enable_compute ? 1 : 0

  name = "${var.project_name}-alerts"
}

# Email Subscription
resource "aws_sns_topic_subscription" "email" {
  count = var.enable_monitoring && var.enable_compute && var.alert_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Application Availability Alarm
resource "aws_cloudwatch_metric_alarm" "healthy_hosts" {
  count = var.enable_monitoring && var.enable_compute ? 1 : 0

  alarm_name          = "${var.project_name}-low-healthy-hosts"
  alarm_description   = "Fewer than two healthy application servers"
  comparison_operator = "LessThanThreshold"

  evaluation_periods = 2
  metric_name        = "HealthyHostCount"
  namespace          = "AWS/ApplicationELB"
  period             = 60
  statistic          = "Minimum"
  threshold          = 2
  treat_missing_data = "missing"

  dimensions = {
    LoadBalancer = aws_lb.main[0].arn_suffix
    TargetGroup  = aws_lb_target_group.application[0].arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts[0].arn]
  ok_actions    = [aws_sns_topic.alerts[0].arn]
}