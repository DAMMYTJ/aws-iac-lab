# State is kept in an S3 bucket (in LocalStack), with a lock file next to it
# so two runs can't change the state at the same time.
terraform {
  backend "s3" {
    bucket       = "lab-tfstate"
    key          = "aws-iac-lab/prod/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true

    # Point at LocalStack instead of real AWS.
    endpoints      = { s3 = "http://localhost:4566" }
    use_path_style = true
    access_key     = "test"
    secret_key     = "test"

    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
  }
}
