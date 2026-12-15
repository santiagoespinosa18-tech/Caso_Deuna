variable "name" {
  type = string
}
variable "admin_role_arns" {
  type = list(string)
}
variable "tags" {
  type = map(string)
  default = {
  }
}
