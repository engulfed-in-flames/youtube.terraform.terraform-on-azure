locals {
  prefix         = "demo-${var.environment}-japaneast"
  prefix_no_dash = "demo${var.environment}japaneast"

  common_tags = {
    "environment" = var.environment
    "department"  = "devops"
    "managed_by"  = "terraform"
  }
}
