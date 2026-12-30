output "gallery_resource_group" {
  value = azurerm_resource_group.gallery.name
}

output "build_resource_group" {
  value = azurerm_resource_group.build.name
}

output "gallery_name" {
  value = azurerm_shared_image_gallery.this.name
}

output "image_name" {
  value = azurerm_shared_image.ubuntu.name
}
