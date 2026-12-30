# Identity used by GitHub Actions, no secrets: GitHub OIDC token is exchanged for an Azure token

data "azurerm_subscription" "current" {}

resource "azurerm_user_assigned_identity" "github" {
  name                = "id-golden-github"
  resource_group_name = azurerm_resource_group.gallery.name
  location            = azurerm_resource_group.gallery.location
  tags                = var.tags
}

# Only jobs running in the given GitHub environment can use the identity
resource "azurerm_federated_identity_credential" "github" {
  name                      = "github-environment-${var.github_environment}"
  user_assigned_identity_id = azurerm_user_assigned_identity.github.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "${var.github_oidc_subject_prefix}:environment:${var.github_environment}"
}

# Temporary build VM and its resources
resource "azurerm_role_assignment" "build" {
  scope                = azurerm_resource_group.build.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.github.principal_id
  principal_type       = "ServicePrincipal"
}

# Publishing image versions
resource "azurerm_role_assignment" "publish" {
  scope                = azurerm_shared_image_gallery.this.id
  role_definition_name = "Compute Gallery Artifacts Publisher"
  principal_id         = azurerm_user_assigned_identity.github.principal_id
  principal_type       = "ServicePrincipal"
}

# Packer looks up the Marketplace base image on subscription level
resource "azurerm_role_definition" "marketplace_read" {
  name        = "golden-images-marketplace-read"
  scope       = data.azurerm_subscription.current.id
  description = "Read Marketplace image versions"

  permissions {
    actions = ["Microsoft.Compute/locations/publishers/artifacttypes/offers/skus/versions/read"]
  }

  assignable_scopes = [data.azurerm_subscription.current.id]
}

resource "azurerm_role_assignment" "marketplace_read" {
  scope              = data.azurerm_subscription.current.id
  role_definition_id = azurerm_role_definition.marketplace_read.role_definition_resource_id
  principal_id       = azurerm_user_assigned_identity.github.principal_id
  principal_type     = "ServicePrincipal"
}
