variable "name" {
  type = string
}

variable "vpc_cidr_block" {
  type = string
}

variable "private_subnet_cidr_blocks" {
  type = list(string)

  validation {
    condition     = length(var.private_subnet_cidr_blocks) >= 2
    error_message = "EKS needs private subnets in at least two Availability Zones."
  }
}

variable "public_subnet_cidr_blocks" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
