# Resume Bullet Points

Maximize the impact of your resume by incorporating these professional, metric-driven achievements tailored for specific roles.

---

## 🏗️ For Cloud Solutions / Infrastructure Architects
* **Designed and engineered** a production-ready, highly available multi-tier AWS network topology using Terraform, ensuring high availability by routing traffic across multiple Availability Zones (AZs) using Application Load Balancers.
* **Implemented cost-containment architectures** by incorporating toggleable single-NAT Gateway routing configurations for dev/staging environments, reducing active infrastructure overhead costs by **$32.40/month per environment** while maintaining HA toggles for production.
* **Engineered auto-scaling compute layers** using AWS Launch Templates and target-tracking scaling policies, ensuring the app tier scales dynamically based on CPU thresholds, minimizing waste and maintaining target response latencies under **1.0 second**.

---

## 🌐 For Cloud Network / Systems Engineers
* **Provisioned enterprise VPC structures** spanning public, private, and database subnets with strict route table segregations, establishing complete logical and route isolation for databases (no direct egress/ingress to internet).
* **Managed network path debugging** by configuring stateless Network Access Control Lists (NACLs) at subnet boundaries, utilizing ephemeral port configurations (`1024-65535`) to handle bi-directional NAT Gateway updates and ALB return traffic.
* **Architected central logging pipelines** by establishing VPC Flow Logs streaming to CloudWatch Log Groups with cost-optimized log retention configurations (7-day lifecycle).

---

## 🔒 For Cloud Security Engineers
* **Configured zero-trust administrative boundaries** by deploying private EC2 instances with no public IP allocation, replacing insecure public-facing Bastion host ports with **AWS Systems Manager (SSM) Session Manager**, reducing the network attack surface area by eliminating Port 22 SSH exposures.
* **Enforced advanced IAM policies** and instance profiles using least-privilege principles, enabling secure system log shipping and custom OS metrics uploading to CloudWatch without administrative key generation.
* **Mitigated credential theft and metadata attacks** (SSRF) by configuring Launch Templates to strictly enforce **IMDSv2** (Instance Metadata Service Version 2) token requirements on all compute nodes.

---

## 📊 For DevOps / Site Reliability Engineers (SRE)
* **Authored modular Infrastructure as Code (IaC)** templates in Terraform (v1.5.0+) with structured variables, outputs, and auto-tagging default blocks, reducing deployment provision time from hours to under **5 minutes**.
* **Developed custom CloudWatch infrastructure dashboards** aggregating metrics across EC2 (CPU, network), custom agents (Memory utilization), and ALB (target response time, request counts, healthy host statuses) for rapid diagnostic capability.
* **Configured early warning systems** by implementing CloudWatch Metric Alarms for Auto Scaling Group CPU utilization bottlenecks and Application Load Balancer unhealthy host failures.
* **Created automated bash/PowerShell disaster recovery and teardown scripts** to guarantee complete environment cleanup, avoiding orphaned Elastic IPs, NAT Gateways, and EBS storage volumes.
