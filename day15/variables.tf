# General variables
variable "app_name" {
  type        = string
  description = "The name of the application"
  default     = "demo"
}

variable "cost_center" {
  type        = string
  description = "The code of the internal cost center"
  default     = "1234"
}

variable "owner" {
  type        = string
  description = "The name of the service owner responsible for the resource"
  default     = "DevOps Team"
}

variable "environment" {
  type        = string
  description = "The environment name (dev|stg|prod)"
  default     = "dev"

  validation {
    condition     = contains(["dev", "stg", "prod"], var.environment)
    error_message = "The value of the environment must be one of: dev, stg, prod"
  }
}

variable "impact" {
  type        = string
  description = "Importance of the resource (critical|high|middle|low)"
  default     = "low"

  validation {
    condition     = contains(["critical", "high", "middle", "low"], var.impact)
    error_message = "The value of the impact must be one of: critical, high, middle, low"
  }
}

# Compliance variables
variable "allowed_locations" {
  type        = list(string)
  description = "list of the allowed locations"
  default     = ["Japan East", "Japan West"]
}

variable "allowed_vm_sizes" {
  type        = list(string)
  description = "Allowed VM sizes"
  default     = ["Standard_D2alds_v7"]
}

# Project-specific variables
variable "location" {
  type        = string
  description = "The region where resources are provisioned"
  default     = "Japan East"

  validation {
    condition     = contains(var.allowed_locations, var.location)
    error_message = "The value of the location must be one of: ${join(", ", var.allowed_locations)}"
  }
}

variable "vm_config" {
  type = object({
    size      = string
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  description = "Virtual machine configuration"
  default = {
    size      = "Standard_D2alds_v7"
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  validation {
    condition     = contains(var.allowed_vm_sizes, var.vm_config.size)
    error_message = "The VM size must be one of: ${join(", ", var.allowed_vm_sizes)}"
  }
}
