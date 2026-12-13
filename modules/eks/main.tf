data "aws_eks_cluster_versions" "standard" {
  cluster_type   = "eks"
  version_status = "STANDARD_SUPPORT"

  lifecycle {
    postcondition {
      condition     = length(self.cluster_versions) > 0
      error_message = "EKS returned no Kubernetes versions in standard support in the configured region."
    }
  }
}

locals {
  # Sort major and minor numerically, independent of the API response order.
  versions = {
    for v in data.aws_eks_cluster_versions.standard.cluster_versions :
    format("%05d.%05d", split(".", v.cluster_version)...) => v.cluster_version
  }
  kubernetes_version = coalesce(var.k8s_version, reverse(values(local.versions))[0])
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name                         = var.name
  kubernetes_version           = local.kubernetes_version
  endpoint_private_access      = true
  endpoint_public_access       = length(var.public_access_cidrs) > 0
  endpoint_public_access_cidrs = length(var.public_access_cidrs) > 0 ? var.public_access_cidrs : null

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # The KMS key policy already lets the cluster role use the key, so no extra IAM policy is needed.
  # Leave the security group that EKS creates untagged.
  attach_encryption_policy           = false
  create_primary_security_group_tags = false

  enable_cluster_creator_admin_permissions = var.cluster_admin_arn == ""
  access_entries = var.cluster_admin_arn == "" ? {} : {
    admin = {
      principal_arn = var.cluster_admin_arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  addons = {
    vpc-cni = {
      before_compute = true
      most_recent    = true
    }
    kube-proxy = { most_recent = true }
    coredns    = { most_recent = true }
  }

  eks_managed_node_groups = {
    initial = {
      iam_role_name      = "${var.name}-nodes"
      kubernetes_version = local.kubernetes_version
      ami_type           = "AL2023_x86_64_STANDARD"
      instance_types     = var.node_group.instance_types
      min_size           = var.node_group.min_size
      max_size           = var.node_group.max_size
      desired_size       = var.node_group.desired_size
    }
  }

  tags = var.tags
}
