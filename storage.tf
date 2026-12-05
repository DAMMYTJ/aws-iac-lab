module "data_bucket" {
  source = "./modules/secure-bucket"

  bucket_name      = "lab-${var.environment}-hello"
  key_alias        = "lab-${var.environment}-data"
  reader_role_name = "lab-${var.environment}-data-reader"
}

# The first bucket now lives inside the module. These blocks tell OpenTofu it is
# the same bucket, so it is renamed in the state and not destroyed and recreated.
moved {
  from = aws_s3_bucket.hello
  to   = module.data_bucket.aws_s3_bucket.this
}

moved {
  from = aws_s3_bucket_public_access_block.hello
  to   = module.data_bucket.aws_s3_bucket_public_access_block.this
}

moved {
  from = aws_s3_bucket_versioning.hello
  to   = module.data_bucket.aws_s3_bucket_versioning.this
}
