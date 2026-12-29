![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.10-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-us--east--2-232F3E?logo=amazonwebservices&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/RDS_PostgreSQL-17.7-4169E1?logo=postgresql&logoColor=white)

# Falcon Airlines — Cloud Infrastructure (Terraform / AWS)

Infrastructure as Code (IaC) repository for the **Falcon Airlines** flight reservation system, defining and managing the core production AWS networking, DNS, security boundaries, and frontend delivery resources for [`falconbooking.org`](https://falconbooking.org).

> 🌐 **Live System & Companion Repositories**: Explore the live application at [falconbooking.org](https://falconbooking.org), the Java/Spring Boot backend at [github.com/CamiloLVZ/falcon-booking-api](https://github.com/CamiloLVZ/falcon-booking-api), and the React/TypeScript frontend at [github.com/CamiloLVZ/FalconFrontend](https://github.com/CamiloLVZ/FalconFrontend).

---

## Project Overview

This repository provisions and tracks Falcon Airlines' production AWS edge, DNS, and network security layer using **Terraform** (`>= 1.10`) and the **AWS Provider** (`~> 6.0`) in `us-east-2`.

Rather than managing everything in a single monolithic state, this root module focuses on the declarative, non-secret infrastructure layer—imported from live production without downtime—while intentionally keeping compute, database instances, and bootstrap state outside the state file to avoid circular dependencies and sensitive credential exposure.

---

## Architecture Overview

```mermaid
flowchart LR
    User([User / Browser]) --> CF_DNS[Cloudflare DNS]

    subgraph Frontend Delivery
        CF_DNS -->|CNAME flattening| CloudFront[Amazon CloudFront\nACM TLSv1.2_2025 + SPA Routing]
        CloudFront -->|OAC + SourceArn| S3[(Private S3 Bucket\nfalcon-booking-frontend)]
    end

    subgraph Backend & Data
        CF_DNS -->|NS Delegation| R53[Amazon Route 53\napi.falconbooking.org]
        R53 -->|A Record| EC2[EC2 t3.micro\nCaddy + Spring Boot Docker]
        EC2 -->|Port 5432\nfalcon-ec2-sg -> falcon-rds-sg| RDS[(Private Amazon RDS\nPostgreSQL 17.7)]
    end
```

- **Frontend (`https://falconbooking.org`, `https://www.falconbooking.org`):** Cloudflare DNS (CNAME flattening, DNS-only) → **Amazon CloudFront** (Origin Access Control, ACM TLS certificate in `us-east-1` with `TLSv1.2_2025`, and `403`/`404` → `/index.html` SPA routing) → **Private Amazon S3 Bucket**.
- **Backend API (`https://api.falconbooking.org`):** Cloudflare NS delegation → **Amazon Route 53** Public Hosted Zone → **EC2 `t3.micro`** (Dockerized Spring Boot + Caddy reverse proxy with automatic HTTPS HTTP/2/3) → **Private Amazon RDS PostgreSQL 17.7**.
- **CI/CD (GitHub Actions + OIDC):** Zero static AWS keys. The backend pipeline authenticates via OIDC, pushes Docker images to **Amazon ECR**, and deploys to EC2 via **AWS SSM Run Command**; the frontend pipeline builds and syncs static assets to S3 and invalidates CloudFront.
- **Observability:** CloudWatch Logs (14-day retention), CloudWatch Agent (`mem_used_percent`, `disk_used_percent`), and SNS email alarms.

---

## Highlights

- **Zero-Trust S3 Static Hosting**: The frontend S3 bucket blocks all public access (`block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets`) and grants `s3:GetObject` exclusively to the CloudFront distribution via Origin Access Control (OAC) and `AWS:SourceArn` policy condition.
- **Strict Network Segmentation**: `falcon-rds-sg` allows PostgreSQL (`5432`) ingress *only* from `falcon-ec2-sg`, isolating the database from public internet traffic; `falcon-ec2-sg` exposes only HTTP/HTTPS (`80`/`443`) publicly and restricts SSH (`22`) to a managed prefix list.
- **Serverless State Locking**: Uses Terraform's native S3 state locking (`use_lockfile = true`) on an encrypted, versioned S3 backend—eliminating the operational overhead of a separate DynamoDB lock table.
- **Zero-Downtime Production Import**: Existing production resources (Route 53 zone, Security Groups, S3 bucket, CloudFront distribution) were brought under Terraform management without service interruption.
- **Intentional State Boundaries**: State bucket, EC2, RDS, IAM OIDC roles, and CloudWatch alarms are intentionally excluded from this root state to prevent bootstrapping loops and avoid storing database credentials in `.tfstate`.
- **Consistent Resource Tagging**: Provider-level `default_tags` (`Project`, `Environment`, `ManagedBy`) automatically label all Terraform-managed AWS resources.

---

## Managed Resources

| File | Purpose & Managed Resources |
| --- | --- |
| [`versions.tf`](versions.tf) | Terraform `>= 1.10.0`, `hashicorp/aws ~> 6.0`, encrypted S3 remote backend with native locking (`use_lockfile = true`), and provider `default_tags` |
| [`variables.tf`](variables.tf) | Input variables for `aws_region` (`us-east-2`), `environment` (`prod`), `api_domain` (`api.falconbooking.org`), and `ec2_public_ip` |
| [`security.tf`](security.tf) | `falcon-ec2-sg` (HTTP/HTTPS public ingress, prefix-list-restricted SSH) and private `falcon-rds-sg` (PostgreSQL `5432` from `falcon-ec2-sg` only) |
| [`dns.tf`](dns.tf) | Route 53 Public Hosted Zone for `api.falconbooking.org` and `A` record (`TTL 300`) pointing to the EC2 instance |
| [`frontend.tf`](frontend.tf) | Private S3 bucket (`falcon-booking-frontend`), Public Access Block, OAC bucket policy, and CloudFront distribution (`TLSv1.2_2025`, `Managed-CachingOptimized`, SPA error routing) |
| [`outputs.tf`](outputs.tf) | Exports `ec2_security_group_id`, `rds_security_group_id`, `route53_zone_id`, and `route53_name_servers` |

---

## Tech Stack

- **IaC:** Terraform (`>= 1.10.0`), AWS Provider (`~> 6.0`)
- **Edge & CDN:** Amazon CloudFront, Amazon S3 (Private + OAC), AWS Certificate Manager (ACM)
- **DNS:** Cloudflare DNS, Amazon Route 53
- **Compute & Data:** Amazon EC2 (`t3.micro`), Docker, Caddy, Amazon RDS (PostgreSQL 17.7)
- **Security & CI/CD:** AWS Security Groups, GitHub Actions with AWS OIDC, Amazon ECR, AWS Systems Manager (SSM)
- **Observability:** Amazon CloudWatch Logs & Agent, Amazon SNS

---

## Remote State & Locking

- **Backend:** Encrypted, versioned Amazon S3 bucket (`falcon-tfstate-485106655804` in `us-east-2`, key `falcon-booking/prod/terraform.tfstate`).
- **State Locking:** S3 native locking (`use_lockfile = true`), avoiding a separate DynamoDB table.

---

## Usage

### Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.10.0`
- AWS credentials configured with access to the `us-east-2` account and the remote state S3 bucket

### Commands

```bash
# Initialize providers and S3 remote backend
terraform init

# Verify formatting
terraform fmt -check -recursive

# Validate configuration syntax and references
terraform validate

# Preview infrastructure changes
terraform plan
```

> **Safety Note:** Always inspect `terraform plan` output line by line before running `terraform apply`. Never commit `.terraform/`, `*.tfstate`, or `*.tfvars` files.

---

## Live Demo & Related Repositories

The full Falcon Airlines platform is deployed and publicly accessible:

| Resource | Description | Link |
| --- | --- | --- |
| **Web Frontend App** | Live application to test booking, flights, check-in, and admin flows | [falconbooking.org](https://falconbooking.org) / [www.falconbooking.org](https://www.falconbooking.org) |
| **Backend API** | Production REST API base URL | [api.falconbooking.org](https://api.falconbooking.org) |
| **Swagger UI** | Interactive OpenAPI console to inspect and test endpoints | [api.falconbooking.org/api/swagger-ui/index.html](https://api.falconbooking.org/api/swagger-ui/index.html) |
| **Backend Repository** | Java 21 / Spring Boot 3 REST API, Flyway, Testcontainers, Docker, CI/CD | [github.com/CamiloLVZ/falcon-booking-api](https://github.com/CamiloLVZ/falcon-booking-api) |
| **Frontend Repository** | React 19 / TypeScript / Vite / Tailwind CSS client application | [github.com/CamiloLVZ/FalconFrontend](https://github.com/CamiloLVZ/FalconFrontend) |

This project is for educational and portfolio purposes.

---

## Author

Juan Camilo Londoño Velásquez  
Backend Developer (Java / Spring Boot)
