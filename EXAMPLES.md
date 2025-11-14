# Example: Deploying a Simple Application to GKE

This guide shows how to deploy a simple application after creating the GKE cluster.

## 1. Verify Cluster Access

```powershell
# Set up kubeconfig
gcloud container clusters get-credentials gke-cluster-dev --region us-central1 --project YOUR_PROJECT_ID

# Verify connection
kubectl cluster-info
kubectl get nodes
```

## 2. Deploy a Sample Application

Create a file `nginx-deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
  labels:
    app: nginx
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 250m
            memory: 256Mi
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector:
    app: nginx
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
  type: LoadBalancer
```

Deploy the application:

```powershell
kubectl apply -f nginx-deployment.yaml
kubectl get deployments
kubectl get pods
kubectl get services
```

## 3. Access the Application

Get the external IP:

```powershell
kubectl get service nginx-service
```

Open browser to the external IP address shown.

## 4. Monitor the Deployment

```powershell
# Check pod status
kubectl get pods -o wide

# View logs
kubectl logs <pod-name>

# Describe pod
kubectl describe pod <pod-name>

# Stream logs
kubectl logs -f <pod-name>
```

## 5. Scale the Deployment

```powershell
# Scale replicas
kubectl scale deployment nginx-deployment --replicas 5

# Check updated pods
kubectl get pods
```

## 6. Update the Deployment

```powershell
# Update image
kubectl set image deployment/nginx-deployment nginx=nginx:1.21

# Monitor rollout
kubectl rollout status deployment/nginx-deployment
```

## 7. Clean Up

```powershell
# Delete the deployment and service
kubectl delete -f nginx-deployment.yaml

# Or delete specific resources
kubectl delete deployment nginx-deployment
kubectl delete service nginx-service
```

## Free Tier Considerations

- Load Balancer creates a public IP (billed)
- Persistent volumes incur storage charges
- Keep ingress controllers minimal
- Monitor pod resource usage to avoid node scaling

## Useful kubectl Commands

```powershell
# Get all resources
kubectl get all

# Describe cluster
kubectl describe cluster

# Get resource quotas
kubectl describe nodes

# Execute command in pod
kubectl exec -it <pod-name> -- /bin/bash

# Port forward
kubectl port-forward <pod-name> 8080:80

# View events
kubectl get events --all-namespaces --sort-by='.lastTimestamp'
```

## Monitoring Costs

Always monitor in GCP Console:
1. Go to Billing > Reports
2. Filter by GKE resources
3. Set up budget alerts

Remember: Destroy the cluster when not in use!
