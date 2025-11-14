resource "google_container_cluster" "primary" {
  name                   = var.cluster_name
  location               = var.region
  project                = var.project_id
  network                = var.network_name
  subnetwork             = var.subnet_name
  initial_node_count     = var.initial_node_count
  remove_default_node_pool = true

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  addons_config {
    http_load_balancing {
      disabled = false
    }
    horizontal_pod_autoscaling {
      disabled = false
    }
    network_policy_config {
      disabled = true
    }
  }

  logging_service    = var.enable_stackdriver ? "logging.googleapis.com/kubernetes" : "none"
  monitoring_service = var.enable_stackdriver ? "monitoring.googleapis.com/kubernetes" : "none"

  release_channel {
    channel = "REGULAR"
  }

  maintenance_policy {
    daily_maintenance_window {
      start_time = "03:00"
    }
  }
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.cluster_name}-node-pool"
  cluster    = google_container_cluster.primary.name
  location   = var.region
  project    = var.project_id
  node_count = var.initial_node_count

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    preemptible  = true
    machine_type = var.machine_type
    disk_size_gb = var.disk_size_gb
    disk_type    = "pd-standard"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      env      = "dev"
      nodepool = "${var.cluster_name}-node-pool"
    }

    tags = ["gke-node", var.cluster_name]

    shielded_instance_config {
      enable_secure_boot          = false
      enable_integrity_monitoring = true
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}
