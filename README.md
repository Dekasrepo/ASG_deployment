# Highly Available Web Application on AWS

Terraform configuration for a simple highly available web application across three Availability Zones. The stack provisions a VPC, public subnets, an internet gateway, an Application Load Balancer, and an EC2 Auto Scaling Group.

This is a learning/demo architecture, not a production-ready reference design.

## Architecture

```mermaid
flowchart TD
    U[Internet users] --> ALB[Application Load Balancer]
    subgraph VPC["VPC - three Availability Zones"]
      ALB --> TG[HTTP target group]
      TG --> ASG[EC2 Auto Scaling Group]
      ASG --> EC1[Amazon Linux EC2]
      ASG --> EC2[Amazon Linux EC2]
      ASG --> EC3[Optional scale-out instance]
    end
    ASG -. Terraform-managed .-> TF[Terraform configuration]
    TF -. remote state .-> S3[S3 state bucket]
```

## What it creates

- One VPC with DNS support and hostnames enabled.
- Three public subnets distributed across available Availability Zones.
- An internet gateway and public route table.
- An internet-facing Application Load Balancer listening on HTTP port 80.
- An EC2 security group that accepts application traffic only from the ALB security group.
- An Auto Scaling Group with configurable minimum, desired, and maximum capacity.
- An Amazon Linux 2023 launch template with Apache installed through user data.
- Encrypted gp3 root volumes and IMDSv2 enforcement.
- An S3 remote-state backend configured separately from the source code.

## Prerequisites

- Terraform 1.10 or later.
- AWS CLI configured with credentials for the target account.
- An AWS IAM identity permitted to create the required VPC, EC2, ELB, Auto Scaling, and S3 backend resources.
- An existing S3 bucket for Terraform state. Enable bucket versioning, encryption, and S3 Block Public Access before using it.

The Terraform configuration does not create the backend bucket. Create and secure it separately.

## Configure

1. Clone the repository and enter its directory.
2. Copy the example input file:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Edit `terraform.tfvars` for your region, CIDR ranges, instance size, and capacity.
4. Copy the backend example and replace the bucket placeholder:

   ```bash
   cp backend.hcl.example backend.hcl
   ```

5. Keep `backend.hcl` and `terraform.tfvars` local. They are excluded from Git.

SSH is disabled by default. If SSH is genuinely needed, set `ssh_cidr_blocks` to a narrow, trusted CIDR such as your current public IP with a `/32` suffix, and provide the name of an existing EC2 key pair through `key_name`. Do not use `0.0.0.0/0`.

## Run Terraform manually

Review every plan before applying it:

```bash
terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

To remove resources, run `terraform destroy` manually only after reviewing the plan and confirming that the resources belong to this project.

The GitHub Actions workflow performs formatting and validation only. It does not authenticate to AWS, create infrastructure, apply plans, or destroy resources.

## Outputs

- `alb_dns_name`: DNS name of the Application Load Balancer.
- `autoscaling_group_name`: Name of the Auto Scaling Group.
- `vpc_id`: ID of the created VPC.

## Security and design notes

- The ALB is publicly reachable over HTTP. HTTPS is not configured in this demo.
- EC2 instances are in public subnets and receive public IP addresses so the bootstrap script can install Apache without a NAT gateway. Their security group restricts inbound application traffic to the ALB. For production, use private application subnets with controlled egress through NAT or VPC endpoints.
- SSH ingress is disabled unless an explicit CIDR allow-list is supplied.
- The launch template selects the latest matching Amazon Linux 2023 AMI at plan/apply time; the selected AMI can therefore change over time.
- The S3 state bucket must be secured and versioned. The example backend configuration enables S3 lockfile-based state locking.
- Add HTTPS with ACM, stronger application controls, logging, monitoring, and environment-specific policies before adapting this demo for production.

## Validation scope

GitHub Actions checks Terraform formatting and validates the configuration without initializing the remote backend. It does not run an AWS plan or deployment. No claim of a live AWS deployment is made by this repository.
