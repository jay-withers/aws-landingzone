locals {
  # The Azure/naming module's formula, written out since that module is
  # archived. Length limits:
  # https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations
  name_suffix = var.environment

  # First letter first so it never starts with a digit.
  name_unique_part = substr("${random_string.first_letter.result}${random_string.main.result}", 0, 4)

  names = {
    resource_group = substr("rg-${local.name_suffix}-${local.name_unique_part}", 0, 90)
  }
}
