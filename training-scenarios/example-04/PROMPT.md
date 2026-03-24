# Example 04 – Terraform Scaffolding from Requirements

## Objective
Use GitHub Copilot to generate a complete Terraform configuration from a plain-English requirements document, targeting the Docker provider (runs locally, no cloud subscription needed).

## Context
The file `requirements.md` describes a three-tier web application infrastructure using Docker containers. This uses the `kreuzwerker/docker` Terraform provider so everything runs locally with just Docker and Terraform installed.

## Prerequisites
- Terraform CLI installed
- Docker Desktop running
- No cloud subscriptions needed

## Prompts to Use with Copilot

### Prompt 1 – Generate Full Terraform Configuration
```
Based on the requirements in requirements.md, generate a complete Terraform configuration using the kreuzwerker/docker provider. Structure it as:
- main.tf (provider config and resources)
- variables.tf (all input variables with descriptions and defaults)  
- outputs.tf (output values)
- terraform.tfvars (default non-sensitive values)

Follow Terraform best practices:
- Use consistent naming conventions
- Mark sensitive variables appropriately
- Use locals for repeated values
- Add meaningful descriptions to all variables and outputs
```

### Prompt 2 – Validate and Improve
```
Review the generated Terraform code. Check for:
1. Are all resources from the requirements covered?
2. Is network isolation properly implemented (db-net not accessible from frontend)?
3. Are sensitive values properly handled?
4. Can I run terraform validate on this successfully?
5. Suggest any improvements for production readiness.
```

### Prompt 3 – Add Terraform Validation
```
Add the following to the Terraform configuration:
1. Variable validation blocks (e.g., port ranges, password minimum length)
2. Lifecycle rules for the database volume (prevent_destroy)
3. A depends_on chain ensuring correct startup order: networks → database → app → nginx
4. Generate a supporting nginx.conf and prometheus.yml that the containers expect
```

## Hands-On Validation
After generating the files, participants can actually run:
```bash
terraform init
terraform validate
terraform plan
terraform apply    # This will actually create Docker containers!
terraform destroy  # Clean up
```

## What to Observe
- Does Copilot correctly use the `kreuzwerker/docker` provider?
- Are Docker networks, containers, images, and volumes properly defined?
- Does it separate concerns across files?
- Are variables typed and described?
- Does `terraform validate` pass on the generated code?
- How does it handle the 2 app replicas (count vs. for_each)?

## Expected Terraform Resources
```hcl
docker_network.webapp_net
docker_network.db_net
docker_image.nginx
docker_image.app
docker_image.postgres
docker_image.prometheus
docker_container.nginx
docker_container.app[0], docker_container.app[1]
docker_container.postgres
docker_container.prometheus
docker_volume.postgres_data
docker_volume.nginx_conf
docker_volume.prometheus_conf
```
