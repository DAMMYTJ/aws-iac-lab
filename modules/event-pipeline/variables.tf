variable "name" {
  description = "Prefix used in the names of everything this module creates."
  type        = string
}

variable "max_receive_count" {
  description = "How many times a message is tried before it moves to the dead-letter queue."
  type        = number
  default     = 3
}

variable "log_retention_days" {
  description = "How long the function's logs are kept."
  type        = number
  default     = 14
}
