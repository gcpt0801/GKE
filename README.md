# GKE Terraform Configuration

This repository contains Terraform code to provision a **GKE Standard Cluster** optimized for Google Cloud's free tier.

## Project Structure

```
terraform/
├── environments/
│   └── dev/
│       ├── main.tf              # Main configuration
│       ├── variables.tf         # Variable definitions
│       ├── outputs.tf           # Output definitions
│       └── terraform.tfvars     # Variable values (customize this)
├── modules/
│   ├── gke/                     # GKE cluster module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── network/                 # VPC and networking module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
```

## Prerequisites

1. **GCP Account**: Free tier account with appropriate quotas
2. **Terraform**: Version 1.0 or higher
3. **Google Cloud SDK**: Installed and authenticated
4. **Permissions**: Owner or Editor role on the GCP project

### Setup Google Cloud SDK

```powershell
# Initialize gcloud
gcloud init

# Set your project
gcloud config set project YOUR_PROJECT_ID

# Authenticate
gcloud auth application-default login
```

## Configuration

### 1. Update terraform.tfvars

Edit `terraform/environments/dev/terraform.tfvars` and replace:

```hcl
project_id   = "your-project-id"    # Replace with your GCP project ID
region       = "us-central1"        # Free tier region
cluster_name = "gke-cluster-dev"
```

### 2. Enable Required APIs

```powershell
gcloud services enable container.googleapis.com
gcloud services enable compute.googleapis.com
gcloud services enable servicenetworking.googleapis.com
```

## Deployment

### Initialize Terraform

```powershell
cd terraform/environments/dev
terraform init
```

### Plan the Deployment

```powershell
terraform plan -out=tfplan
```

Review the resources that will be created.

### Apply the Configuration

```powershell
terraform apply tfplan
```

Wait for the cluster to be created (this may take 5-10 minutes).

### Get Kubeconfig

```powershell
gcloud container clusters get-credentials gke-cluster-dev --region us-central1 --project YOUR_PROJECT_ID
```

### Verify Cluster

```powershell
kubectl get nodes
kubectl get pods --all-namespaces
```

## Free Tier Optimization

This configuration includes the following optimizations:

- **Preemptible Nodes**: Cost-effective nodes that can be interrupted
- **e2-medium Machine Type**: Suitable for small workloads
- **1 Initial Node**: Starts with minimal resources
- **Auto-scaling**: Max 3 nodes to prevent unexpected costs
- **Disabled Stackdriver**: Optional logging/monitoring disabled by default
- **Network Policy**: Disabled to reduce resource usage
- **File Store CSI Driver**: Disabled

## Cleanup

To avoid unnecessary charges, destroy the cluster when not in use:

```powershell
cd terraform/environments/dev
terraform destroy
```

Confirm by typing `yes` when prompted.

## Outputs

After successful deployment, Terraform will output:

- `kubernetes_cluster_name`: Cluster name
- `kubernetes_cluster_host`: Cluster endpoint
- `region`: GCP region
- `project_id`: GCP project ID
- `network_name`: VPC network name
- `subnet_name`: VPC subnet name

## Troubleshooting

### API Not Enabled
```powershell
gcloud services enable container.googleapis.com compute.googleapis.com
```

### Quota Exceeded
Check your quota limits in the GCP Console and request increases if needed.

### Authentication Issues
```powershell
gcloud auth application-default login
```

### Destroy Failed
If `terraform destroy` fails, delete resources manually via GCP Console.

## Cost Estimates

- **Free Tier Limit**: 1 zonal cluster (master and 3 nodes)
- **Preemptible Node**: ~$0.01/hour (vs $0.03/hour for standard)
- **Estimated Monthly Cost**: ~$7-15 USD with preemptible nodes

## Additional Resources

- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [GKE Documentation](https://cloud.google.com/kubernetes-engine/docs)
- [Google Cloud Free Tier](https://cloud.google.com/free)
- [kubectl Documentation](https://kubernetes.io/docs/reference/kubectl/)

## Support

For issues or questions:
1. Check GCP Console for error messages
2. Review Terraform logs: `TF_LOG=DEBUG terraform apply`
3. Consult GCP documentation and community forums
