locals {
  # Identifies every resource that belongs to this stack.
  tags = merge(var.tags, { Stack = var.name })
}

module "network" {
  source = "./modules/network"

  name                       = var.name
  vpc_cidr_block             = var.vpc_cidr_block
  private_subnet_cidr_blocks = var.private_subnet_cidr_blocks
  public_subnet_cidr_blocks  = var.public_subnet_cidr_blocks
  tags                       = local.tags
}

module "cluster" {
  source = "./modules/eks"

  name                = var.name
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.private_subnet_ids
  k8s_version         = var.k8s_version
  cluster_admin_arn   = var.cluster_admin_arn
  public_access_cidrs = var.public_access_cidrs
  tags                = local.tags

  node_group = {
    instance_types = ["t3.micro"]
    min_size       = 2
    max_size       = 20
    desired_size   = 4
  }
}

# Preserve the upstream module addresses in state across the local module split.
moved {
  from = module.vpc
  to   = module.network.module.vpc
}

moved {
  from = module.eks
  to   = module.cluster.module.eks
}
