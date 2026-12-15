variable "bucket_name" {
  type = string
}
variable "kms_key_arn" {
  type = string
}
variable "glacier_transition_days" {
  type    = number
  default = 90
}
variable "noncurrent_expiration_days" {
  type    = number
  default = 365
}
variable "tags" {
  type = map(string)
  default = {
  }
}
