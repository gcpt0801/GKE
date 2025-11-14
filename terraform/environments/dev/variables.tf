variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region for GKE cluster"
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = "gke-cluster-dev"
}

variable "machine_type" {
  description = "Machine type for GKE nodes (free tier compatible)"
  type        = string
  default     = "e2-medium"
}

variable "initial_node_count" {
  description = "Initial number of nodes in the node pool"
  type        = number
  default     = 1
}

variable "min_node_count" {
  description = "Minimum number of nodes in the node pool"
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of nodes in the node pool"
  type        = number
  default     = 3
}

variable "disk_size_gb" {
  description = "Disk size in GB for each node"
  type        = number
  default     = 30
}

variable "enable_ip_alias" {
  description = "Enable IP aliasing for the cluster"
  type        = bool
  default     = true
}

variable "enable_stackdriver" {
  description = "Enable Stackdriver logging and monitoring"
  type        = bool
  default     = false
}
