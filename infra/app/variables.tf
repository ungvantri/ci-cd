variable "region" {
  type    = string
  default = "us-east-1"
}

variable "owner" {
  type    = string
  default = "24110361"
}

variable "name_prefix" {
  type    = string
  default = "cicd"
}

variable "image_tag" {
  type    = string
  default = "cbc784e"
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "log_retention_days" {
  type    = number
  default = 7
}