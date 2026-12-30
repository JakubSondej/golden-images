variable "subscription_id" {
  type    = string
  default = env("ARM_SUBSCRIPTION_ID")
}

variable "allowed_ip" {
  description = "Public IP address allowed to reach the temporary build VM over SSH"
  type        = string
}

variable "vm_size" {
  type    = string
  default = "Standard_B2s_v2"
}

variable "location" {
  type    = string
  default = "spaincentral"
}

# Names below must match the Terraform configuration in infra/
variable "build_resource_group" {
  type    = string
  default = "rg-golden-build"
}

variable "gallery_resource_group" {
  type    = string
  default = "rg-golden-gallery"
}

variable "gallery_name" {
  type    = string
  default = "galgolden"
}

variable "image_name" {
  type    = string
  default = "ubuntu-2404-cis"
}

variable "image_version" {
  type    = string
  default = "0.2.1"
}

variable "build_id" {
  description = "Tag used to find leftover build resources"
  type        = string
  default     = "local"
}
