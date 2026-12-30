packer {
  required_plugins {
    azure = {
      source  = "github.com/hashicorp/azure"
      version = "~> 2.0"
    }
  }
}

source "azure-arm" "ubuntu" {
  use_azure_cli_auth = true
  subscription_id    = var.subscription_id

  # Base image
  os_type         = "Linux"
  image_publisher = "Canonical"
  image_offer     = "ubuntu-24_04-lts"
  image_sku       = "server"

  # Temporary build VM (location is taken from the resource group)
  build_resource_group_name = var.build_resource_group
  vm_size                   = var.vm_size
  security_type             = "TrustedLaunch"
  secure_boot_enabled       = true
  vtpm_enabled              = true

  communicator                 = "ssh"
  ssh_username                 = "packer"
  allowed_inbound_ip_addresses = [var.allowed_ip]

  shared_image_gallery_destination {
    subscription         = var.subscription_id
    resource_group       = var.gallery_resource_group
    gallery_name         = var.gallery_name
    image_name           = var.image_name
    image_version        = var.image_version
    storage_account_type = "Standard_LRS"

    target_region {
      name = var.location
    }
  }

  azure_tags = {
    project = "golden-images"
  }
}

build {
  sources = ["source.azure-arm.ubuntu"]

  provisioner "shell" {
    execute_command = "chmod +x {{ .Path }}; sudo -E sh -c '{{ .Vars }} {{ .Path }}'"
    script          = "${path.root}/scripts/update.sh"
  }

  # Generalize the VM, must stay the last provisioner
  provisioner "shell" {
    execute_command = "chmod +x {{ .Path }}; sudo -E sh -c '{{ .Vars }} {{ .Path }}'"
    inline_shebang  = "/bin/sh -e"
    inline = [
      "cloud-init clean --logs",
      "/usr/sbin/waagent -force -deprovision+user",
      "sync",
    ]
  }
}
