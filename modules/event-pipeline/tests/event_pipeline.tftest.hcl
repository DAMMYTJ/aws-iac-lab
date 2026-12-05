mock_provider "aws" {
  # The pretend provider invents random text for ARNs, and the function and the
  # queue mapping check that they look like real ones, so give them real-looking ARNs.
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/test-processor"
    }
  }

  mock_resource "aws_sqs_queue" {
    defaults = {
      arn = "arn:aws:sqs:us-east-1:123456789012:test-jobs"
    }
  }

  mock_resource "aws_dynamodb_table" {
    defaults = {
      arn = "arn:aws:dynamodb:us-east-1:123456789012:table/test-results"
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/lambda/test-processor"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name = "test"
}

run "failed_messages_go_to_a_dead_letter_queue_after_three_tries" {
  command = plan

  assert {
    condition     = jsondecode(aws_sqs_queue.jobs.redrive_policy).maxReceiveCount == 3
    error_message = "Messages should move to the dead-letter queue after 3 tries."
  }
}

run "queue_waits_longer_than_the_function_runs" {
  command = plan

  assert {
    condition     = aws_sqs_queue.jobs.visibility_timeout_seconds > aws_lambda_function.processor.timeout
    error_message = "The queue visibility timeout must be longer than the function timeout."
  }
}

run "table_is_on_demand_with_backups" {
  command = plan

  assert {
    condition     = aws_dynamodb_table.results.billing_mode == "PAY_PER_REQUEST" && aws_dynamodb_table.results.point_in_time_recovery[0].enabled == true
    error_message = "The table should be on-demand with point-in-time recovery."
  }
}
