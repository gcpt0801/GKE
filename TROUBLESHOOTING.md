# Validation & Troubleshooting Guide

## Pre-Deployment Validation

Run these checks before deploying:

### 1. Validate Terraform Configuration

```powershell
cd terraform/environments/dev

# Format check
terraform fmt -check -recursive ../../

# Validation
terraform validate

# Plan (recommended)
terraform plan -out=tfplan
```

### 2. Check GCP Configuration

```powershell
# Verify authentication
gcloud auth list

# Check active project
gcloud config get-value project

# List quotas
gcloud compute project-info describe --project=YOUR_PROJECT_ID

# Check enabled APIs
gcloud services list --enabled
```

### 3. Pre-Flight Checks

```powershell
# Verify tools versions
gcloud --version
terraform -version
kubectl version --client

# Test GCP connectivity
gcloud compute instances list

# Test Terraform connectivity
terraform providers
```

## Common Issues and Solutions

### Issue: "No declaration found for var.X"

**Cause**: Variable is used in a module but not declared in variables.tf

**Solution**: 
1. Check module's `variables.tf` file
2. Ensure all variables are declared
3. Run `terraform validate`

```powershell
terraform validate
terraform fmt -recursive
```

### Issue: "Quota 'CPUS' exceeded"

**Cause**: Project quota too low for requested resources

**Solution**:
```powershell
# Check quotas
gcloud compute project-info describe --project=YOUR_PROJECT_ID

# Request quota increase:
# 1. Go to GCP Console
# 2. APIs & Services > Quotas
# 3. Filter by region and resource
# 4. Select and click "Edit Quotas"
```

### Issue: "The caller does not have permission"

**Cause**: Service account missing required roles

**Solution**:
```powershell
# Add required roles
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member=user:YOUR_EMAIL \
  --role=roles/container.admin

gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member=user:YOUR_EMAIL \
  --role=roles/compute.admin
```

### Issue: "API [container.googleapis.com] not enabled"

**Cause**: Required APIs not enabled

**Solution**:
```powershell
# Enable container API
gcloud services enable container.googleapis.com --project=YOUR_PROJECT_ID

# Enable compute API
gcloud services enable compute.googleapis.com --project=YOUR_PROJECT_ID

# Wait a moment for propagation
Start-Sleep -Seconds 10
```

### Issue: "Error: cannot verify the first certificate"

**Cause**: SSL/TLS certificate issue (usually on Windows)

**Solution**:
```powershell
# Update certificates
gcloud components update

# Reinstall kubectl
gcloud components install kubectl

# For Windows, ensure certificates are up to date
# Restart terminal and try again
```

### Issue: "Error getting credentials: error: exec plugin not found"

**Cause**: gke-gcloud-auth-plugin not installed

**Solution**:
```powershell
# Install the plugin
gcloud components install gke-gcloud-auth-plugin

# Update kubeconfig
gcloud container clusters get-credentials gke-cluster-dev --region us-central1
```

### Issue: Terraform State Lock

**Cause**: Previous operation did not complete cleanly

**Solution**:
```powershell
# Check for locks
terraform force-unlock LOCK_ID

# Or, recreate state (if safe)
# Back up first!
terraform state pull > backup.tfstate
terraform state rm module.gke_cluster
```

## Post-Deployment Validation

### Verify Cluster Creation

```powershell
# Check cluster status
gcloud container clusters describe gke-cluster-dev --region us-central1 --format=json | ConvertFrom-Json

# List all clusters
gcloud container clusters list --region us-central1

# Check node pools
gcloud container node-pools list --cluster=gke-cluster-dev --region us-central1
```

### Verify Networking

```powershell
# List VPC networks
gcloud compute networks list

# List subnets
gcloud compute networks subnets list --network=gke-cluster-dev-network

# Verify firewall rules
gcloud compute firewall-rules list --filter="network:gke-cluster-dev-network"
```

### Test kubectl Access

```powershell
# Configure kubectl
gcloud container clusters get-credentials gke-cluster-dev --region us-central1

# Test connection
kubectl cluster-info
kubectl get nodes
kubectl get namespaces
kubectl get all --all-namespaces
```

### Verify Nodes

```powershell
# List nodes
kubectl get nodes -o wide

# Check node resources
kubectl describe nodes

# Check node capacity
kubectl top nodes

# Check pod resource usage
kubectl top pods -A
```

## Debugging Commands

### Enable Debug Logging

```powershell
# Terraform debug
$env:TF_LOG = "DEBUG"
terraform plan

# Disable debug
Remove-Item env:TF_LOG
```

### Inspect Terraform State

```powershell
# Show state
terraform show

# Show state in JSON
terraform show -json

# Backup state
Copy-Item terraform.tfstate terraform.tfstate.backup
```

### Check GKE Cluster Events

```powershell
# View cluster events
gcloud container clusters describe gke-cluster-dev --region us-central1 --format="table(status)"

# Check operation status
gcloud container operations list --region us-central1

# Describe specific operation
gcloud container operations describe OPERATION_ID --region us-central1
```

### Monitor Logs

```powershell
# Cluster logs (if logging enabled)
kubectl logs -n kube-system deployment/coredns

# Pod events
kubectl get events -A --sort-by='.lastTimestamp'

# Detailed pod info
kubectl describe pod POD_NAME -n NAMESPACE

# Pod logs
kubectl logs POD_NAME -n NAMESPACE
```

## Performance Validation

### Check Resource Utilization

```powershell
# Node utilization
kubectl top nodes

# Pod utilization
kubectl top pods -A

# Resource requests/limits
kubectl describe nodes | grep -A 10 "Allocated resources"

# Node capacity
kubectl get nodes -o custom-columns=NAME:.metadata.name,CPU:.status.allocatable.cpu,MEMORY:.status.allocatable.memory
```

### Network Testing

```powershell
# Test pod connectivity
kubectl run test-pod --image=busybox --rm -it -- sh

# Inside pod:
# wget https://kubernetes.default/api/v1/ --ca-certificate=/run/secrets/kubernetes.io/serviceaccount/ca.crt --header="Authorization: Bearer $(cat /run/secrets/kubernetes.io/serviceaccount/token)"
```

## Cost Monitoring

```powershell
# View current month's costs
gcloud billing accounts list

# Export billing data
gcloud billing export create-table \
  --dataset=billing_dataset \
  --table_name=billing_table \
  --billing-account=BILLING_ACCOUNT_ID

# Set up budget alert
gcloud billing budgets create \
  --billing-account=BILLING_ACCOUNT_ID \
  --display-name="GKE Budget" \
  --budget-amount=50 \
  --threshold-rule=percent=50,percent=100
```

## Cleanup and Recovery

### Safe Cleanup

```powershell
# Drain nodes before destroy
kubectl drain NODE_NAME --ignore-daemonsets --delete-emptydir-data

# Remove all applications
kubectl delete all --all

# Delete persistent volumes
kubectl delete pv --all

# Then destroy infrastructure
terraform destroy
```

### State Recovery

```powershell
# List state backups
Get-Item terraform.tfstate*

# Restore from backup
Copy-Item terraform.tfstate.backup terraform.tfstate

# Refresh state
terraform refresh
```

## Performance Tuning

### For Development

```hcl
# terraform.tfvars - minimal setup
machine_type       = "e2-micro"
initial_node_count = 1
max_node_count     = 2
enable_stackdriver = false
```

### For Light Production

```hcl
# terraform.tfvars - moderate setup
machine_type       = "e2-medium"
initial_node_count = 2
max_node_count     = 5
enable_stackdriver = true
```

## Health Check Commands

Create a script `health-check.ps1`:

```powershell
#!/usr/bin/env pwsh

Write-Host "=== GKE Cluster Health Check ===" -ForegroundColor Cyan
Write-Host ""

# Cluster status
Write-Host "Cluster Status:" -ForegroundColor Yellow
gcloud container clusters describe gke-cluster-dev --region us-central1 --format="table(status,masterVersion,nodeVersion)"

# Node status
Write-Host "`nNode Status:" -ForegroundColor Yellow
kubectl get nodes

# Pod status
Write-Host "`nPod Status:" -ForegroundColor Yellow
kubectl get pods -A

# Resource usage
Write-Host "`nResource Usage:" -ForegroundColor Yellow
kubectl top nodes
kubectl top pods -A

# Network check
Write-Host "`nNetwork Status:" -ForegroundColor Yellow
gcloud compute networks list --filter="name:gke-cluster-dev*"

Write-Host "`nHealth check complete!" -ForegroundColor Green
```

Run with: `powershell ./health-check.ps1`

## Regular Maintenance

### Daily
- Monitor costs in GCP Console
- Check cluster status
- Review pod logs for errors

### Weekly
- Run `terraform plan` to check drift
- Review resource utilization
- Check for security updates

### Monthly
- Update Kubernetes version
- Review and optimize node count
- Clean up unused resources
