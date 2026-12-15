output "aurora_writer_endpoint" {
  value = module.aurora.cluster_endpoint
}
output "aurora_reader_endpoint" {
  value = module.aurora.cluster_reader_endpoint
}
output "s3_bucket_name" {
  value = module.bucket.bucket_id
}
output "secret_arn" {
  value = module.secret.secret_arn
}
output "kms_key_arn" {
  value = module.kms.key_arn
}
