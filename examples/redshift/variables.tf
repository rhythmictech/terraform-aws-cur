variable "redshift_master_password" {
  description = "Master password for RedShift cluster"
  type        = string
  sensitive   = true
  default     = "TempPassword123!"

  validation {
    condition     = length(var.redshift_master_password) >= 8
    error_message = "RedShift master password must be at least 8 characters long."
  }
}

variable "redshift_node_type" {
  description = "Node type for RedShift cluster"
  type        = string
  default     = "dc2.large"

  validation {
    condition = contains([
      "dc2.large", "dc2.8xlarge", "ds2.xlarge", "ds2.8xlarge",
      "ra3.xlplus", "ra3.4xlarge", "ra3.16xlarge"
    ], var.redshift_node_type)
    error_message = "RedShift node type must be a valid RedShift node type."
  }
}

variable "redshift_cluster_type" {
  description = "Cluster type for RedShift cluster (single-node or multi-node)"
  type        = string
  default     = "single-node"

  validation {
    condition     = contains(["single-node", "multi-node"], var.redshift_cluster_type)
    error_message = "RedShift cluster type must be either 'single-node' or 'multi-node'."
  }
}

variable "redshift_number_of_nodes" {
  description = "Number of nodes in the RedShift cluster (only used for multi-node clusters)"
  type        = number
  default     = 1

  validation {
    condition     = var.redshift_number_of_nodes >= 1 && var.redshift_number_of_nodes <= 128
    error_message = "Number of RedShift nodes must be between 1 and 128."
  }
}
