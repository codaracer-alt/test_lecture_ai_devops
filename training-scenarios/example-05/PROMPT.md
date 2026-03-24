# Example 05 – Creating Kubernetes Resource Templates

## Objective
Use GitHub Copilot to generate a complete set of Kubernetes manifests from an application deployment specification.

## Context
The file `app-spec.md` describes the deployment requirements for a microservice called "order-service". Copilot must generate all the necessary Kubernetes resources.

## Prerequisites
- No Kubernetes cluster needed
- Validation only: `docker run --rm -v $(pwd):/manifests bitnami/kubectl:latest --dry-run=client -f /manifests/` (optional)
- Or just review generated YAML for correctness

## Prompts to Use with Copilot

### Prompt 1 – Generate All Manifests
```
Based on the application spec in app-spec.md, generate a complete set of Kubernetes manifests. Create separate YAML files for each resource:

1. namespace.yaml - Namespace "order-service"
2. configmap.yaml - ConfigMap with environment variables
3. secret.yaml - Secret templates (with placeholder base64 values)
4. deployment.yaml - Deployment with all probes, resources, security context
5. service.yaml - ClusterIP Service
6. ingress.yaml - Ingress with TLS
7. hpa.yaml - HorizontalPodAutoscaler
8. pdb.yaml - PodDisruptionBudget

Use Kubernetes best practices:
- Add standard labels (app.kubernetes.io/name, version, component, managed-by)
- Set securityContext at both pod and container level
- Include all health checks from the spec
```

### Prompt 2 – Add Kustomize Overlay
```
Create a Kustomize structure for this application:
- base/ directory with all the manifests
- overlays/staging/ with reduced replicas (1) and different LOG_LEVEL (debug)
- overlays/production/ with the full spec values
Generate kustomization.yaml for each directory.
```

### Prompt 3 – Validate and Harden
```
Review all generated manifests for security issues:
1. Is the container running as non-root?
2. Is the filesystem read-only?
3. Are capabilities dropped?
4. Is there a NetworkPolicy to restrict traffic?
5. Generate a NetworkPolicy that only allows traffic from the ingress controller namespace.
```

## What to Observe
- Does Copilot generate correct Kubernetes API versions?
- Are all labels consistent across resources?
- Does the Deployment properly reference the ConfigMap and Secret?
- Are the probe definitions correct (paths, ports, timing)?
- Does the HPA use the correct `autoscaling/v2` API?
- How does it handle the pod anti-affinity expression?
- Does it set `securityContext.runAsNonRoot: true`?

## Expected Resources
- Namespace, ConfigMap, Secret
- Deployment with 3 replicas, rolling update, probes, resources, security context
- Service (ClusterIP, port 80 → 8080)
- Ingress with TLS and path `/api/orders`
- HPA (min 3, max 10, CPU + memory targets)
- PDB (minAvailable: 2)
- Optional: NetworkPolicy, ServiceAccount
