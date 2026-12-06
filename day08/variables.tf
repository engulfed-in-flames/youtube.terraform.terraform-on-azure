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

variable "storage_account_name_suffixes" {
  type        = set(string)
  description = "list of the storage account name"
  default     = ["foo", "bar", "baz"]
}
