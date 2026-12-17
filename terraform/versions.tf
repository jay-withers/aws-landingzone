terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    # The random part of the resource names (locals.naming.tf).
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
