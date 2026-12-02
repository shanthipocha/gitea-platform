variable "location" {
  type    = string
  default = "canadacentral"
}

variable "project" {
  type    = string
  default = "gitea"
}

variable "vnet_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "aks_subnet_cidr" {
  type    = string
  default = "10.10.0.0/22"
}

variable "postgres_subnet_cidr" {
  type    = string
  default = "10.10.4.0/24"
}
