output "data_bucket" {
  description = "Name of the encrypted data bucket."
  value       = module.data_bucket.bucket_name
}

output "data_key_arn" {
  value = module.data_bucket.kms_key_arn
}

output "data_reader_role_arn" {
  value = module.data_bucket.reader_role_arn
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "queue_url" {
  value = module.pipeline.queue_url
}

output "table_name" {
  value = module.pipeline.table_name
}

output "function_name" {
  value = module.pipeline.function_name
}
