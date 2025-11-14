output "kubernetes_cluster_name" {
  description = "GKE Cluster Name"
  value       = module.gke_cluster.cluster_name
}

output "kubernetes_cluster_host" {
  description = "GKE Cluster Host"
  value       = module.gke_cluster.cluster_host
  sensitive   = true
}

output "region" {
  description = "GCP region"
  value       = var.region
}

output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "network_name" {
  description = "VPC Network Name"
  value       = module.gke_network.network_name
}

output "subnet_name" {
  description = "VPC Subnet Name"
  value       = module.gke_network.subnet_name
}
