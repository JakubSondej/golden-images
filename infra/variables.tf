variable "location" {
  description = "Azure region (limited by the subscription policy)"
  type        = string
  default     = "spaincentral"
}

variable "gallery_name" {
  description = "Azure Compute Gallery name (hyphens are not allowed)"
  type        = string
  default     = "galgolden"
}

variable "image_name" {
  description = "Image definition name in the gallery"
  type        = string
  default     = "ubuntu-2404-cis"
}

variable "tags" {
  description = "Tags added to all resources"
  type        = map(string)
  default = {
    project = "golden-images"
  }
}

variable "github_oidc_subject_prefix" {
  description = "Subject prefix of GitHub OIDC tokens for this repository (immutable format with IDs)"
  type        = string
  default     = "repo:JakubSondej@75470468/golden-images@1517811375"
}

variable "github_environment" {
  description = "GitHub environment allowed to log in to Azure"
  type        = string
  default     = "azure"
}
