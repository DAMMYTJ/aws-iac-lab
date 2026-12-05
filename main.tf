locals {
  tags = {
    Project     = "aws-iac-lab"
    Environment = var.environment
    ManagedBy   = "opentofu"
  }
}

# First resource: a private, versioned bucket.
resource "aws_s3_bucket" "hello" {
  bucket = "lab-${var.environment}-hello"
}

resource "aws_s3_bucket_public_access_block" "hello" {
  bucket = aws_s3_bucket.hello.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "hello" {
  bucket = aws_s3_bucket.hello.id

  versioning_configuration {
    status = "Enabled"
  }
}
