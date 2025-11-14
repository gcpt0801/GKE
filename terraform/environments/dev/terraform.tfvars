# GCP Configuration
project_id   = "your-project-id"  # Replace with your GCP project ID
region       = "us-central1"      # Free tier available in us-central1
cluster_name = "gke-cluster-dev"

# Node Configuration (free tier optimized)
machine_type       = "e2-medium"  # e2-medium is within free tier limits
initial_node_count = 1            # Start with 1 node for free tier
min_node_count     = 1
max_node_count     = 3
disk_size_gb       = 30           # Minimum disk size

# Features
enable_ip_alias    = true
enable_stackdriver = false        # Disable for cost savings
