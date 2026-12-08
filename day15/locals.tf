locals {
  normalized_location = lower(replace(var.location, "/\\s+/", ""))
  prefix              = "${var.app_name}-${var.environment}-${local.normalized_location}"
  prefix_no_dash      = replace(local.prefix, "-", "")

  my_ip_cidr = "${chomp(data.http.my_ip.response_body)}/32"

  common_tags = {
    "AppName"     = var.app_name
    "CostCenter"  = var.cost_center
    "Owner"       = var.owner
    "Environment" = var.environment
    "Impact"      = var.impact
    "managed_by"  = "terraform"
  }
}
