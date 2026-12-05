output "hello_bucket" {
  description = "Name of the first bucket."
  value       = aws_s3_bucket.hello.bucket
}
