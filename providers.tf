# =============================================================================
# PROVIDER CONFIGURATION
# =============================================================================
# This file tells Terraform which provider (plugin) to download and use.
# The provider is like a "driver" that lets Terraform talk to VirtualBox.

# "terraform { }" block - Terraform settings (NOT resource creation)
terraform {

  # "required_providers" - list of plugins Terraform needs to download
  required_providers {

    # We name this provider "virtualbox" (can be any name, but must match usage)
    virtualbox = {

      # "source" = where to find this provider plugin
      # "terra-farm/virtualbox" means:
      #   registry.terraform.io/terra-farm/virtualbox
      source = "terra-farm/virtualbox"

      # "version" = which version to use (must match exactly with "=")
      # "0.2.2-alpha.1" is the only stable version of this provider
      version = "0.2.2-alpha.1"
    }
  }
}
