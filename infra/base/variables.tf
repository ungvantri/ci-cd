variable "region" {
  type    = string
  default = "us-east-1"
}

variable "owner" {
  type    = string
  default = "24110361"
}

variable "mssv" {
  type    = string
  default = "24110361"
}

variable "name_prefix" {
  type    = string
  default = "cicd"
}

variable "my_ip_cidr" {
  type = string
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "runner_instance_type" {
  type    = string
  default = "t3.small"
}
