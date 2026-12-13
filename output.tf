output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = module.cluster.cluster_name
}

output "cluster_version" {
  description = "Kubernetes minor version for the EKS cluster"
  value       = module.cluster.cluster_version
}

output "cluster_endpoint" {
  description = "Endpoint for the Kubernetes API server"
  value       = module.cluster.cluster_endpoint
}

output "cluster_platform_version" {
  description = "EKS platform version for the cluster"
  value       = module.cluster.cluster_platform_version
}

output "cluster_status" {
  description = "Current status of the EKS cluster"
  value       = module.cluster.cluster_status
}

output "configure_kubectl" {
  description = "Run with an AWS identity that has cluster access to update your kubeconfig"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.cluster.cluster_name} --alias ${module.cluster.cluster_name}"
}
