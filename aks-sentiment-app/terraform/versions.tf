# Terraform version and provider requirements
# This ensures everyone uses compatible versions

terraform {
  # Require Terraform version 1.0 or higher
  required_version = ">= 1.0"

  # Define required providers
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80" # Use 3.80.x - compatible but allows patch updates
    }
  }
}

# Configure the Azure Provider
provider "azurerm" {
  features {
    # This is required by the provider
    # We can add feature flags here if needed
    resource_group {
      # Prevent accidental deletion of resource groups with resources
      prevent_deletion_if_contains_resources = true
    }
  }
}