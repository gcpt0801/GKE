# GKE Terraform Project - Configuration Summary

## Overview

This Terraform project provisions a **Google Kubernetes Engine (GKE) Standard Cluster** optimized for GCP's free tier with minimal costs.

## File Structure

```
GKE/
├── README.md                          # Full documentation
├── QUICKSTART.md                      # Quick reference guide
├── EXAMPLES.md                        # Deployment examples
├── .gitignore                         # Git ignore rules
├── setup.ps1                          # Setup automation script
├── destroy.ps1                        # Cleanup automation script
│
└── terraform/
    ├── environments/
    │   └── dev/
    │       ├── main.tf               # Module composition
    │       ├── variables.tf          # Input variables
    │       ├── outputs.tf            # Output values
    │       └── terraform.tfvars      # Variable values (customize here)
    │
    └── modules/
        ├── gke/
        │   ├── main.tf              # GKE cluster resource definition
        │   ├── variables.tf         # GKE module input variables
        │   └── outputs.tf           # GKE module outputs
        │
        └── network/
            ├── main.tf              # VPC, subnet, firewall resources
            ├── variables.tf         # Network module input variables
            └── outputs.tf           # Network module outputs
```

## Configuration Details

### Network Module (`modules/network/`)
Creates VPC infrastructure with:
- Google Compute Network
- Subnet with secondary IP ranges (pods and services)
- Firewall rules for internal and SSH access
- CIDR ranges optimized for free tier

### GKE Module (`modules/gke/`)
Provisions Kubernetes cluster with:
- GKE Standard Cluster (1 control plane)
- Node pool with auto-scaling (1-3 nodes)
- Preemptible nodes (70% cost savings)
- e2-medium machine type (free tier compatible)
- IP aliasing enabled
- Auto-repair and auto-upgrade enabled
- Logging/monitoring disabled by default

### Environment Configuration (`environments/dev/`)
Orchestrates deployment:
- Combines network and GKE modules
- Defines inputs and outputs
- Links resource dependencies

## Key Features for Free Tier

| Feature | Benefit |
|---------|---------|
| Preemptible Nodes | 70% cheaper than standard |
| e2-medium Instance | Smallest cost-effective VM |
| 1 Initial Node | Minimal resource allocation |
| Auto-scaling (1-3) | Prevents unexpected costs |
| No Stackdriver | Avoids monitoring costs |
| IP Aliasing | Network efficiency |

## Variable Defaults

| Variable | Default | Free Tier Note |
|----------|---------|---------------|
| `machine_type` | e2-medium | Good for dev/test |
| `initial_node_count` | 1 | Minimal start |
| `min_node_count` | 1 | Always running |
| `max_node_count` | 3 | Cost cap |
| `disk_size_gb` | 30 | Minimum viable |
| `enable_stackdriver` | false | Cost savings |
| `region` | us-central1 | Free tier region |

## Deployment Process

### 1. Preparation
```powershell
# Install prerequisites
gcloud init
terraform init
```

### 2. Configuration
Edit `terraform/environments/dev/terraform.tfvars`:
```hcl
project_id = "your-gcp-project-id"
region     = "us-central1"
```

### 3. Validation
```powershell
cd terraform/environments/dev
terraform plan
```

### 4. Deployment
```powershell
terraform apply
```

### 5. Access
```powershell
gcloud container clusters get-credentials gke-cluster-dev --region us-central1
kubectl get nodes
```

## Cost Optimization Tips

1. **Use Preemptible Nodes**: Automatically enabled (70% savings)
2. **Monitor Node Usage**: Scale down max_node_count if needed
3. **Disable Unused Services**: Stackdriver logging is disabled
4. **Regular Cleanup**: Destroy cluster when not in use
5. **Set Budget Alerts**: In GCP Console billing settings

## Security Considerations

- IP aliasing enabled for network security
- Service account scopes limited to cloud-platform
- Shielded GKE enabled (integrity monitoring)
- Firewall rules restrict external SSH access
- Network policies can be enabled if needed

## Maintenance

### Auto Maintenance
- Daily maintenance window at 03:00 UTC
- Regular channel for stable updates
- Auto-repair and auto-upgrade enabled

### Manual Updates
```powershell
# View cluster status
gcloud container clusters describe gke-cluster-dev --region us-central1

# Update cluster
gcloud container clusters upgrade gke-cluster-dev --region us-central1

# Update node pool
gcloud container node-pools update default-pool \
  --cluster=gke-cluster-dev \
  --region=us-central1
```

## Troubleshooting

### Issue: Quota Exceeded
**Solution**: Request quota increase in GCP Console

### Issue: API Not Enabled
**Solution**: Run setup script or enable manually:
```powershell
gcloud services enable container.googleapis.com
```

### Issue: Authentication Error
**Solution**: Re-authenticate:
```powershell
gcloud auth application-default login
```

### Issue: State Lock
**Solution**: Remote backend configuration (optional):
```hcl
backend "gcs" {
  bucket = "your-terraform-state-bucket"
  prefix = "gke/dev"
}
```

## Monitoring and Logging

### Via kubectl
```powershell
kubectl logs <pod-name>
kubectl describe pod <pod-name>
kubectl top nodes
kubectl top pods
```

### Via GCP Console
1. Kubernetes Engine > Clusters
2. Workloads tab
3. Storage > Persistent Volumes

## Scaling Operations

### Horizontal Scaling (More Nodes)
Edit `terraform.tfvars`:
```hcl
max_node_count = 5  # Increase if needed
```

### Vertical Scaling (Larger Nodes)
Edit `terraform.tfvars`:
```hcl
machine_type = "e2-standard-2"  # Larger machine
```

## Cleanup Checklist

Before destroying:
- [ ] Backup any persistent data
- [ ] Delete load balancers and services
- [ ] Remove persistent volume claims
- [ ] Verify no ongoing deployments
- [ ] Check billing dashboard

Destroy cluster:
```powershell
terraform destroy
```

## References

- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/)
- [GKE Documentation](https://cloud.google.com/kubernetes-engine/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices.html)
- [GCP Free Tier](https://cloud.google.com/free)

## Support Resources

- **Terraform Issues**: `TF_LOG=DEBUG terraform apply`
- **GCP Issues**: GCP Console > Support > Create Case
- **kubectl Issues**: Run `kubectl troubleshoot`
- **Community**: Stack Overflow, GitHub Discussions

## Next Steps

1. Review `QUICKSTART.md` for immediate deployment
2. Run `setup.ps1` for automated configuration
3. Refer to `EXAMPLES.md` for sample workloads
4. Monitor costs daily in GCP Console
5. Document your cluster configuration
