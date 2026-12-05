module "network" {
  source = "../../modules/network"

  name                 = "lab-${var.environment}"
  cidr_block           = "10.1.0.0/16"
  azs                  = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.1.0.0/24", "10.1.1.0/24"]
  private_subnet_cidrs = ["10.1.10.0/24", "10.1.11.0/24"]
}
