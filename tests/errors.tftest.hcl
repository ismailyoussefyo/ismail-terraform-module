mock_provider "aws" {}

variables {
  function_name = "example-worker"
  topic_arn     = "arn:aws:sns:us-east-1:123456789012:example-alerts"
}

run "default_alarm" {
  command = plan
  assert {
    condition = (
      aws_cloudwatch_metric_alarm.errors.namespace == "AWS/Lambda" &&
      aws_cloudwatch_metric_alarm.errors.metric_name == "Errors" &&
      aws_cloudwatch_metric_alarm.errors.dimensions == tomap({ FunctionName = var.function_name }) &&
      aws_cloudwatch_metric_alarm.errors.alarm_name == "example-worker-errors"
    )
    error_message = "The alarm must monitor the selected Lambda function."
  }
  assert {
    condition = (
      aws_cloudwatch_metric_alarm.errors.statistic == "Sum" &&
      aws_cloudwatch_metric_alarm.errors.period == 300 &&
      aws_cloudwatch_metric_alarm.errors.evaluation_periods == 1 &&
      aws_cloudwatch_metric_alarm.errors.threshold == 1 &&
      aws_cloudwatch_metric_alarm.errors.comparison_operator == "GreaterThanOrEqualToThreshold" &&
      aws_cloudwatch_metric_alarm.errors.treat_missing_data == "notBreaching"
    )
    error_message = "One error within five minutes must trigger the alarm."
  }
  assert {
    condition = (
      aws_cloudwatch_metric_alarm.errors.actions_enabled &&
      one(aws_cloudwatch_metric_alarm.errors.alarm_actions) == var.topic_arn &&
      one(aws_cloudwatch_metric_alarm.errors.ok_actions) == var.topic_arn
    )
    error_message = "Both transitions must notify the supplied topic."
  }
}

run "custom_threshold" {
  command = plan
  variables { error_threshold = 3 }
  assert {
    condition     = aws_cloudwatch_metric_alarm.errors.threshold == 3
    error_message = "The threshold override must reach the alarm."
  }
}

run "zero" {
  command = plan
  variables { error_threshold = 0 }
  expect_failures = [var.error_threshold]
}

run "fraction" {
  command = plan
  variables { error_threshold = 1.5 }
  expect_failures = [var.error_threshold]
}

run "negative" {
  command = plan
  variables { error_threshold = -1 }
  expect_failures = [var.error_threshold]
}

run "bad_function" {
  command = plan
  variables { function_name = "bad/name" }
  expect_failures = [var.function_name]
}

run "bad_topic" {
  command = plan
  variables { topic_arn = "arn:aws:sqs:us-east-1:123456789012:queue" }
  expect_failures = [var.topic_arn]
}
