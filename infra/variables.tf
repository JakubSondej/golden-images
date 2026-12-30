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
