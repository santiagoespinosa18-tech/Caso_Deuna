variable "name" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "app_security_group_ids" {
  type = list(string)
}
variable "kms_key_arn" {
  type = string
}
variable "database_name" {
  type = string
}
variable "master_username" {
  type = string
}
variable "master_password" {
  type      = string
  sensitive = true
}
variable "instance_class" {
  type    = string
  default = "db.r6g.large"
}
variable "engine_version" {
  type    = string
  default = "16.4"
}
variable "backup_retention_period" {
  type    = number
  default = 14
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "tags" {
  type = map(string)
  default = {
  }
}
