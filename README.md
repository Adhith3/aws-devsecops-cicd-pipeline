# AWS DevSecOps CI/CD Pipeline

An end-to-end AWS DevSecOps project demonstrating automated container security scanning, image publishing, and application deployment using Bitbucket Pipelines and AWS services.

## Project Overview

This project implements an automated CI/CD pipeline for a containerized Nginx web application.

The pipeline performs Dockerfile security analysis, container image vulnerability scanning, application testing, publishing to Amazon Elastic Container Registry (ECR), and deployment to Amazon Elastic Container Service (ECS) using AWS Fargate.

The objective is to integrate security checks into the CI/CD workflow and automate the deployment process.

## Architecture

```mermaid
flowchart TD
    A["Bitbucket Repository"] --> B["Bitbucket Pipelines"]
    B --> C["Checkov - Dockerfile Scan"]
    C --> D["Docker Image Build"]
    D --> E["Trivy - Image Vulnerability Scan"]
    E --> F["Local Container Testing"]
    F --> G["Amazon ECR"]
    G --> H["Amazon ECS - AWS Fargate"]
    H --> I["Amazon CloudWatch"]
```

## Technologies Used

| Technology | Purpose |
|---|---|
| Bitbucket Pipelines | CI/CD orchestration |
| Docker | Container image creation and testing |
| Checkov | Dockerfile security analysis |
| Trivy | Container image vulnerability scanning |
| Amazon ECR | Container image registry |
| Amazon ECS | Container orchestration |
| AWS Fargate | Serverless container compute |
| Amazon CloudWatch | Centralized application logging |
| AWS CLI | AWS service interaction |
| Bash and Python | Deployment automation |

## CI/CD Pipeline Workflow

The pipeline executes the following stages:

1. **Dockerfile Security Scan:** Checkov analyzes the Dockerfile for security misconfigurations.
2. **Docker Image Build:** Builds the Nginx application image.
3. **Image Vulnerability Scan:** Trivy scans the container image. HIGH and CRITICAL vulnerabilities cause the pipeline to fail.
4. **Application Testing:** Runs the container locally with a read-only filesystem and validates the HTTP response.
5. **Amazon ECR Authentication:** Authenticates with Amazon ECR using AWS credentials supplied through Bitbucket repository variables.
6. **Image Publishing:** Tags the image using the Bitbucket commit hash and pushes it to Amazon ECR.
7. **ECS Deployment:** Retrieves the current ECS task definition, updates the container image, registers a new task definition revision, and updates the ECS service.
8. **Deployment Validation:** Waits for the ECS service to reach a stable state.

## Container Security Implementation

The Nginx container includes several hardening measures:

- Runs as a non-root user.
- Uses a read-only filesystem during local container testing.
- Uses temporary filesystems for writable temporary directories.
- Redirects Nginx logs to standard output and standard error.
- Includes a container health check.
- Updates the `libxml2` package to address the identified security vulnerability.

## Repository Structure

```text
aws-devsecops-lab/
│
├── .dockerignore
├── .gitignore
├── Dockerfile
├── README.md
├── bitbucket-pipelines.yml
│
├── docker-entrypoint.d/
│   └── 05-create-nginx-temp-dirs.sh
│
├── scripts/
│   └── deploy_ecs.sh
│
└── src/
    └── index.html
```

## Prerequisites

To reproduce this project, you need:

- An AWS account.
- A Bitbucket repository with Pipelines enabled.
- Docker.
- An Amazon ECR repository.
- An ECS cluster and service configured to use AWS Fargate.
- An ECS task definition with the required execution role and logging configuration.
- AWS IAM permissions for ECR and ECS operations.

## Bitbucket Repository Variables

Configure the following repository variables in Bitbucket:

| Variable | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | AWS access key |
| `AWS_SECRET_ACCESS_KEY` | AWS secret access key |
| `AWS_ACCOUNT_ID` | AWS account ID |
| `AWS_DEFAULT_REGION` | AWS deployment region |
| `ECR_REPOSITORY` | Amazon ECR repository name |

Keep AWS credentials secured using Bitbucket's secured repository variables. Use appropriately scoped IAM permissions.

## Deployment Configuration

The deployment script uses configurable AWS account, region, and ECR repository values.

The ECS cluster and service names are configured in `scripts/deploy_ecs.sh` and should be updated when reproducing the project in another AWS environment.

The deployment script expects a task definition containing exactly one container.

## Running the Application Locally

Build the Docker image:

```bash
docker build -t aws-devsecops-lab:v5 .
```

Run the container:

```bash
docker run -d \
  --name aws-devsecops-lab \
  --read-only \
  --tmpfs /tmp:rw,nosuid,size=64m,uid=101,gid=101 \
  -p 8080:8080 \
  aws-devsecops-lab:v5
```

Access the application:

```text
http://localhost:8080
```

Stop and remove the container:

```bash
docker rm -f aws-devsecops-lab
```

## Key Learning Outcomes

- Implemented an end-to-end CI/CD pipeline using Bitbucket Pipelines.
- Integrated Checkov and Trivy into automated security scanning.
- Built and hardened Docker container images.
- Published container images to Amazon ECR.
- Automated ECS task definition updates and service deployments.
- Used AWS CLI and scripting to automate AWS operations.
- Integrated container deployment with centralized CloudWatch logging.

## Cost Considerations

AWS ECS Fargate, ECR storage, and CloudWatch usage may incur charges. Review AWS pricing and monitor resource usage when reproducing this project. Clean up resources when they are no longer required.

---

**Project Type:** Hands-on AWS DevSecOps / CI/CD Implementation

**CI/CD Platform:** Bitbucket Pipelines

**Cloud Platform:** Amazon Web Services (AWS)
