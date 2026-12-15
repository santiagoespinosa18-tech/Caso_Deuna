variable "name" {
  type = string
}
variable "kms_key_arn" {
  type = string
}
variable "username" {
  type = string
}
variable "password" {
  type      = string
  sensitive = true
}
variable "host" {
  type = string
}
variable "port" {
  type    = number
  default = 5432
}
variable "dbname" {
  type = string
}
variable "cluster_identifier" {
  type    = string
  default = ""
}
variable "rotation_lambda_arn" {
  type = string
}
variable "rotation_days" {
  type    = number
  default = 30
}
variable "allowed_role_arns" {
  type = list(string)
}
variable "tags" {
  type = map(string)
  default = {
  }
}
