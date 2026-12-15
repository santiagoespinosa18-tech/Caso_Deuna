variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_id" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Provide private subnets in at least two AZs."
  }
}
variable "app_security_group_ids" {
  type        = list(string)
  description = "Existing ECS/task SGs allowed to connect to Aurora."
}
variable "data_bucket_name" {
  type = string
}
variable "database_name" {
  type    = string
  default = "deunadb"
}
variable "instance_class" {
  type    = string
  default = "db.r6g.large"
}
variable "backup_retention_period" {
  type    = number
  default = 14
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "kms_admin_role_arns" {
  type = list(string)
}
variable "secret_reader_role_arns" {
  type        = list(string)
  description = "Runtime roles allowed GetSecretValue; exclude human users."
}
variable "rotation_lambda_arn" {
  type        = string
  description = "ARN of tested Secrets Manager PostgreSQL rotation Lambda in the DB VPC."
}
variable "secret_rotation_days" {
  type    = number
  default = 30
}
variable "s3_noncurrent_expiration_days" {
  type    = number
  default = 365
}
variable "s3_glacier_transition_days" {
  type    = number
  default = 90
}
variable "tags" {
  type = map(string)
  default = {
    System = "deuna", Environment = "prod", DataClassification = "confidential-financial", ManagedBy = "terraform"
  }
}
