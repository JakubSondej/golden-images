terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Subscription ID comes from the ARM_SUBSCRIPTION_ID environment variable
provider "azurerm" {
  features {}

  # Required providers are registered manually, do not register anything else
  resource_provider_registrations = "none"
}
