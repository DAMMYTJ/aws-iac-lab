variable "bucket_name" {
  description = "Name of the bucket."
  type        = string
}

variable "key_alias" {
  description = "Alias for the KMS key, without the alias/ prefix."
  type        = string
}

variable "reader_role_name" {
  description = "Name of the IAM role that can read from the bucket and nothing else."
  type        = string
}

variable "reader_service" {
  description = "AWS service allowed to assume the reader role."
  type        = string
  default     = "lambda.amazonaws.com"
}
