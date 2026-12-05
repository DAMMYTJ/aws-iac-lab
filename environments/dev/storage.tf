module "data_bucket" {
  source = "../../modules/secure-bucket"

  bucket_name      = "lab-${var.environment}-data"
  key_alias        = "lab-${var.environment}-data"
  reader_role_name = "lab-${var.environment}-data-reader"
}
