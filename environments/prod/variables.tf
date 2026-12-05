variable "region" {
  description = "AWS region to use."
  type        = string
  default     = "us-east-1"
}

variable "endpoint" {
  description = "Where the AWS API answers. LocalStack runs on this address."
  type        = string
  default     = "http://localhost:4566"
}

variable "environment" {
  description = "Environment name, used in resource names and tags."
  type        = string
  default     = "prod"
}
