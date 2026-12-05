variable "environment" {
  type        = string
  description = "Type of the environment (dev|stg|prod)"
  default     = "dev"
}

variable "allowed_locations" {
  type        = list(string)
  description = "list of the allowed locations"
  default     = ["Japan East", "Japan West"]
}

variable "network_config" {
  type        = tuple([string, string, number])
  description = "Network configuration (VNET address, subnet address, subnet mask)"
  default     = ["10.0.0.0/16", "10.0.2.0", 24]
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
}
