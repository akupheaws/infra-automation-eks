variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Private worker and control-plane subnets across at least two Availability Zones."
  type        = list(string)
}

variable "k8s_version" {
  description = "Optional minor version for staged upgrades. Empty selects the newest standard-support release."
  type        = string
  default     = ""
}

variable "cluster_admin_arn" {
  type    = string
  default = ""
}

variable "public_access_cidrs" {
  type    = list(string)
  default = []
}

variable "node_group" {
  type = object({
    instance_types = list(string)
    min_size       = number
    max_size       = number
    desired_size   = number
  })

  validation {
    condition     = var.node_group.min_size <= var.node_group.desired_size && var.node_group.desired_size <= var.node_group.max_size
    error_message = "The desired number of nodes must fall between min_size and max_size."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
