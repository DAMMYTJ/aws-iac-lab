output "queue_url" {
  value = aws_sqs_queue.jobs.url
}

output "dead_letter_queue_url" {
  value = aws_sqs_queue.dead_letter.url
}

output "table_name" {
  value = aws_dynamodb_table.results.name
}

output "function_name" {
  value = aws_lambda_function.processor.function_name
}
