variable "name" {
  description = "Prefix used in the names of everything this module creates."
  type        = string
}

variable "cidr_block" {
  description = "IP range for the whole VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid CIDR range, for example 10.0.0.0/16."
  }
}

variable "azs" {
  description = "Availability zones to spread subnets over. One public and one private subnet is made per zone."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2
    error_message = "Use at least two availability zones."
  }
}

variable "public_subnet_cidrs" {
  description = "One CIDR per zone, in the same order as azs."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "One CIDR per zone, in the same order as azs."
  type        = list(string)
}

variable "app_port" {
  description = "Port the app tier listens on. Only the web security group may reach it."
  type        = number
  default     = 8080
}
