resource "azurerm_resource_group" "gallery" {
  name     = "rg-golden-gallery"
  location = var.location
  tags     = var.tags
}

# Holds only temporary Packer build resources
resource "azurerm_resource_group" "build" {
  name     = "rg-golden-build"
  location = var.location
  tags     = var.tags
}

resource "azurerm_shared_image_gallery" "this" {
  name                = var.gallery_name
  resource_group_name = azurerm_resource_group.gallery.name
  location            = azurerm_resource_group.gallery.location
  description         = "Hardened golden images"
  tags                = var.tags
}

resource "azurerm_shared_image" "ubuntu" {
  name                = var.image_name
  gallery_name        = azurerm_shared_image_gallery.this.name
  resource_group_name = azurerm_resource_group.gallery.name
  location            = azurerm_resource_group.gallery.location
  os_type             = "Linux"
  hyper_v_generation  = "V2"

  trusted_launch_enabled = true

  identifier {
    publisher = "GoldenImages"
    offer     = "ubuntu-server"
    sku       = "24_04-cis-l1"
  }

  tags = var.tags
}
