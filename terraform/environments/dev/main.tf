terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # Uncomment this block after creating a GCS bucket for state management
  # backend "gcs" {
  #   bucket = "your-terraform-state-bucket"
  #   prefix = "gke/dev"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "gke_network" {
  source = "../../modules/network"

  project_id = var.project_id
  region     = var.region
  network_name = "${var.cluster_name}-network"
  subnet_name  = "${var.cluster_name}-subnet"
}

module "gke_cluster" {
  source = "../../modules/gke"

  project_id         = var.project_id
  region             = var.region
  cluster_name       = var.cluster_name
  network_name       = module.gke_network.network_name
  subnet_name        = module.gke_network.subnet_name
  machine_type       = var.machine_type
  initial_node_count = var.initial_node_count
  min_node_count     = var.min_node_count
  max_node_count     = var.max_node_count
  disk_size_gb       = var.disk_size_gb
  enable_ip_alias    = var.enable_ip_alias
  enable_stackdriver = var.enable_stackdriver
}
