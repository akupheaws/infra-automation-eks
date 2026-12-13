variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  type    = string
  default = "myapp-eks"
}

variable "k8s_version" {
  description = "Optional EKS minor version for staged upgrades. Defaults to the latest in standard support in this region."
  type        = string
  default     = ""
  nullable    = false

  validation {
    condition     = var.k8s_version == "" || can(regex("^[0-9]+[.][0-9]+$", var.k8s_version))
    error_message = "Use a Kubernetes major.minor version, for example 1.37."
  }
}

variable "cluster_admin_arn" {
  description = "IAM role or user to grant cluster administration. Defaults to the Terraform caller."
  type        = string
  default     = ""
  nullable    = false
}

variable "public_access_cidrs" {
  description = "IPv4 CIDRs allowed to reach the public Kubernetes API. An empty list keeps the endpoint private."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.public_access_cidrs : can(cidrnetmask(cidr)) && !endswith(cidr, "/0")])
    error_message = "Provide specific IPv4 CIDRs, for example [\"203.0.113.8/32\"]."
  }
}

variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}

variable "private_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

variable "tags" {
  type    = map(string)
  default = { App = "eks-devsecops" }
}
