mock_provider "azurerm" {}

run "plan_with_defaults" {
  # apply, not plan: the name's random part is only known after apply.
  command = apply

  variables {
    environment = "dev"
    location    = "uksouth"
  }

  assert {
    condition     = output.environment == "dev"
    error_message = "output environment did not match the requested environment"
  }

  assert {
    condition     = azurerm_resource_group.this.location == "uksouth"
    error_message = "resource group location did not match the requested location"
  }

  assert {
    condition     = strcontains(azurerm_resource_group.this.name, "dev")
    error_message = "resource group name did not include the environment"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["environment"] == "dev"
    error_message = "resource group did not receive the default environment tag"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["managed-by"] == "terraform"
    error_message = "resource group did not receive the default managed-by tag"
  }
}

run "resource_group_name_is_rg_environment_and_a_four_character_unique_part" {
  command = apply

  variables {
    environment = "prd"
  }

  assert {
    condition     = can(regex("^rg-prd-[a-z][a-z0-9]{3}$", azurerm_resource_group.this.name))
    error_message = "resource group name was not rg-<environment>-<letter + 3 lowercase alphanumerics>: ${azurerm_resource_group.this.name}"
  }
}

run "resource_group_name_takes_its_unique_part_from_the_random_strings" {
  command = apply
  # Its own state, or earlier runs' random strings would win over the overrides.
  state_key = "seeded_random"

  variables {
    environment = "dev"
  }

  override_resource {
    target = random_string.first_letter
    values = { result = "q" }
  }

  override_resource {
    target = random_string.main
    values = { result = "1w2e3r4t5y6u7i8o9p0asdfghjklzxcvbnmqwertyuiopasdfghjklzxcvbn" }
  }

  assert {
    condition     = azurerm_resource_group.this.name == "rg-dev-q1w2"
    error_message = "resource group name was not the Azure/naming name_unique formula: ${azurerm_resource_group.this.name}"
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "not-a-real-environment"
    location    = "uksouth"
  }

  expect_failures = [var.environment]
}

run "uses_default_location_when_unset" {
  command = apply

  variables {
    environment = "stg"
  }

  assert {
    condition     = azurerm_resource_group.this.location == "westeurope"
    error_message = "resource group did not fall back to the default location"
  }
}

run "custom_tags_merge_with_defaults" {
  command = apply

  variables {
    environment = "dev"
    location    = "uksouth"
    tags = {
      managed-by = "pulumi" # overrides the module's default
      owner      = "platform-team"
    }
  }

  assert {
    condition     = azurerm_resource_group.this.tags["managed-by"] == "pulumi"
    error_message = "caller-supplied tags did not override the default managed-by tag"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["owner"] == "platform-team"
    error_message = "caller-supplied tags were not applied to the resource group"
  }

  assert {
    condition     = azurerm_resource_group.this.tags["environment"] == "dev"
    error_message = "default environment tag should still be present when not overridden"
  }
}
