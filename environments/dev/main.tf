locals {
  tags = {
    Project     = "aws-iac-lab"
    Environment = var.environment
    ManagedBy   = "opentofu"
  }
}
