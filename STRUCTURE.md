# Project Structure Overview

## Complete Directory Tree

```
GKE/
├── 📄 README.md                           (Full documentation - START HERE)
├── 📄 QUICKSTART.md                       (Quick reference guide - 5 minutes)
├── 📄 PROJECT_SUMMARY.md                  (Configuration details & guide)
├── 📄 EXAMPLES.md                         (Deployment examples)
├── 📄 TROUBLESHOOTING.md                  (Issues & solutions)
├── .gitignore                             (Git configuration)
├── setup.ps1                              (Automated setup script)
├── destroy.ps1                            (Cleanup script)
│
└── terraform/
    ├── environments/
    │   └── dev/
    │       ├── main.tf                    (Compose modules)
    │       ├── variables.tf               (Input variable definitions)
    │       ├── outputs.tf                 (Output value definitions)
    │       └── terraform.tfvars           (⭐ CUSTOMIZE THIS FILE)
    │
    └── modules/
        ├── gke/
        │   ├── main.tf                    (GKE cluster resource)
        │   ├── variables.tf               (GKE module inputs)
        │   └── outputs.tf                 (GKE module outputs)
        │
        └── network/
            ├── main.tf                    (VPC, subnet, firewall)
            ├── variables.tf               (Network module inputs)
            └── outputs.tf                 (Network module outputs)
```

## File Descriptions

### Documentation Files

| File | Purpose | Read Time |
|------|---------|-----------|
| `README.md` | Complete setup and usage guide | 15 min |
| `QUICKSTART.md` | Fast-track deployment steps | 5 min |
| `PROJECT_SUMMARY.md` | Detailed configuration reference | 10 min |
| `EXAMPLES.md` | Sample applications & kubectl commands | 10 min |
| `TROUBLESHOOTING.md` | Problems and solutions | 5 min (as needed) |

### Automation Scripts

| File | Purpose | When to Use |
|------|---------|------------|
| `setup.ps1` | Automated cluster setup | First deployment |
| `destroy.ps1` | Safe cluster destruction | When cleaning up |

### Terraform Configuration

#### Environment: `terraform/environments/dev/`

| File | Purpose |
|------|---------|
| `main.tf` | Orchestrates both modules (network + GKE) |
| `variables.tf` | Declares all input variables |
| `outputs.tf` | Defines cluster outputs |
| `terraform.tfvars` | **⭐ Set your values here** |

#### Module: `terraform/modules/gke/`

| File | Purpose |
|------|---------|
| `main.tf` | GKE cluster & node pool resources |
| `variables.tf` | GKE module input specifications |
| `outputs.tf` | Cluster name, host, endpoint info |

#### Module: `terraform/modules/network/`

| File | Purpose |
|------|---------|
| `main.tf` | VPC network, subnet, firewall rules |
| `variables.tf` | Network module input specifications |
| `outputs.tf` | Network and subnet names/IDs |

## Quick Navigation

### I want to...

**Deploy a cluster quickly:**
1. Read `QUICKSTART.md`
2. Run `setup.ps1`
3. Test with `kubectl get nodes`

**Understand the setup:**
1. Read `README.md`
2. Review `PROJECT_SUMMARY.md`
3. Check `terraform/environments/dev/terraform.tfvars`

**Troubleshoot issues:**
1. Consult `TROUBLESHOOTING.md`
2. Check GCP Console
3. Run validation commands

**Deploy applications:**
1. Review `EXAMPLES.md`
2. Create your `kubectl` manifests
3. Deploy with `kubectl apply`

**Avoid unexpected costs:**
1. Read `README.md` → Free Tier Optimization
2. Monitor GCP Console → Billing
3. Run `destroy.ps1` when done

## Configuration Checklist

Before deployment, ensure:

- [ ] Read `README.md` or `QUICKSTART.md`
- [ ] Installed Google Cloud SDK
- [ ] Ran `gcloud init` and authenticated
- [ ] Set project ID: `gcloud config set project YOUR_PROJECT_ID`
- [ ] Enabled APIs: `gcloud services enable container.googleapis.com`
- [ ] **Edited `terraform/environments/dev/terraform.tfvars`** with your project ID
- [ ] Reviewed free tier limits and costs

## Deployment Checklist

Ready to deploy? Follow this order:

1. **Validate Configuration**
   ```powershell
   cd terraform/environments/dev
   terraform validate
   terraform plan
   ```

2. **Review Plan**
   - Check that resources match your expectations
   - Verify region is us-central1 (free tier)
   - Confirm node count is reasonable

3. **Deploy**
   ```powershell
   terraform apply
   ```
   (Wait 5-10 minutes for cluster creation)

4. **Connect**
   ```powershell
   gcloud container clusters get-credentials gke-cluster-dev --region us-central1
   kubectl get nodes
   ```

5. **Test**
   ```powershell
   kubectl run test-pod --image=busybox -- sleep 3600
   kubectl get pods
   kubectl delete pod test-pod
   ```

## Cleanup Checklist

When ready to remove resources:

1. **Delete Applications**
   ```powershell
   kubectl delete all --all
   kubectl delete pv --all
   ```

2. **Destroy Infrastructure**
   ```powershell
   terraform destroy
   ```
   (Confirm by typing 'yes')

3. **Verify Cleanup**
   ```powershell
   gcloud container clusters list --region us-central1
   gcloud compute networks list
   ```

## Key Files to Edit

### ⭐ CRITICAL: terraform.tfvars

This is the ONLY file you MUST edit:

```hcl
project_id   = "YOUR_PROJECT_ID"  # Replace with your GCP project
region       = "us-central1"      # Keep for free tier
cluster_name = "gke-cluster-dev"  # Optional: customize
```

### Optional Customizations

Edit `terraform/environments/dev/variables.tf` to change:
- Machine type (`machine_type`)
- Number of nodes (`initial_node_count`, `min_node_count`, `max_node_count`)
- Disk size (`disk_size_gb`)
- Enable monitoring (`enable_stackdriver`)

## Common Modifications

### To use fewer resources:
```hcl
machine_type       = "e2-micro"
initial_node_count = 1
max_node_count     = 2
```

### To enable monitoring:
```hcl
enable_stackdriver = true
```

### To use a different region:
```hcl
region = "us-east1"  # Not free tier - avoid!
```

## Support Resources

| Need | Resource |
|------|----------|
| Terraform help | `terraform -help`, `terraform -help apply` |
| GCP docs | [cloud.google.com/docs](https://cloud.google.com/docs) |
| GKE docs | [cloud.google.com/kubernetes-engine](https://cloud.google.com/kubernetes-engine) |
| kubectl docs | `kubectl --help`, [kubernetes.io](https://kubernetes.io) |
| Debug terraform | Set `$env:TF_LOG = "DEBUG"` |
| View all resources | `terraform show` |

## Important Notes

⚠️ **Always:**
- Keep `enable_stackdriver = false` to save costs
- Start with `max_node_count = 3` to control costs
- Destroy cluster when not in use
- Monitor GCP Console billing daily

✅ **Benefits of this setup:**
- Free control plane
- Preemptible nodes (70% savings)
- Minimal machine size
- Auto-scaling protection
- Production-ready features

## File Sizes (Reference)

| File | Size | Purpose |
|------|------|---------|
| `README.md` | ~8 KB | Full documentation |
| `terraform/environments/dev/main.tf` | ~1 KB | Module composition |
| `terraform/modules/gke/main.tf` | ~3 KB | Cluster definition |
| `terraform/modules/network/main.tf` | ~2 KB | Network definition |

**Total Code: ~15 KB** (very lightweight)

## Next Steps

1. ✅ Review this structure overview
2. 📖 Read appropriate documentation (README or QUICKSTART)
3. ✏️ Edit `terraform/environments/dev/terraform.tfvars`
4. 🚀 Run `setup.ps1` or manual commands
5. ✔️ Test with `kubectl`
6. 🧹 Remember to destroy when done!

