locals {
  prefix         = "demo-${var.environment}-japaneast"
  prefix_no_dash = "demo${var.environment}japaneast"

  my_ip_cidr = "${chomp(data.http.my_ip.response_body)}/32"

  common_tags = {
    "environment" = var.environment
    "department"  = "devops"
    "managed_by"  = "terraform"
  }
}
