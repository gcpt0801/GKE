# GKE Terraform - Quick Start

This quick reference covers the essential steps to deploy a GKE cluster.

## Prerequisites Checklist

- [ ] GCP project created with free tier enabled
- [ ] Google Cloud SDK installed
- [ ] Terraform installed (v1.0+)
- [ ] `gcloud` authenticated

## Quick Start Commands

### 1. Authenticate to GCP
```powershell
gcloud init
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
```

### 2. Enable Required APIs
```powershell
gcloud services enable container.googleapis.com compute.googleapis.com
```

### 3. Configure Variables
Edit `terraform/environments/dev/terraform.tfvars`:
```hcl
project_id = "YOUR_PROJECT_ID"
region     = "us-central1"
```

### 4. Deploy Cluster
```powershell
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### 5. Connect to Cluster
```powershell
gcloud container clusters get-credentials gke-cluster-dev --region us-central1
kubectl get nodes
```

## Free Tier Limits

- 1 zonal cluster (free control plane)
- Up to 3 nodes per cluster
- $0 management cost, pay only for compute/network

## Cost-Saving Features

✓ Preemptible nodes (~70% cheaper)
✓ e2-medium instance type (smallest available)
✓ Single initial node with auto-scaling
✓ Monitoring disabled by default

## Important: Cleanup

**Remember to destroy when not in use:**
```powershell
terraform destroy
```

## Verify Deployment

```powershell
# Check cluster status
gcloud container clusters describe gke-cluster-dev --region us-central1

# Check nodes
kubectl get nodes
kubectl describe node

# Check pods
kubectl get pods -A
```

## Next Steps

1. Deploy sample applications using `kubectl`
2. Configure ingress and load balancers
3. Set up persistent volumes if needed
4. Configure CI/CD pipelines
5. Monitor costs in GCP Console

## Useful Links

- [Terraform Docs](https://www.terraform.io/docs)
- [GKE Best Practices](https://cloud.google.com/kubernetes-engine/docs/best-practices)
- [kubectl Cheatsheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
