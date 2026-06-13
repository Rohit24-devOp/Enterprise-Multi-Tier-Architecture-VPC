# Enterprise Multi-Tier AWS Network Architecture

[![Terraform](https://img.shields.io/badge/IaC-Terraform%20%3E%3D1.5.0-623CE4.svg?style=flat&logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900.svg?style=flat&logo=amazon-aws)](https://aws.amazon.com/)
[![Security](https://img.shields.io/badge/Security-Least%20Privilege%20Maturity-green.svg?style=flat)](https://aws.amazon.com/security/)

A production-grade, highly secure, and auto-scaling multi-tier AWS network architecture built using Terraform. This repository implements a fully isolated, robust networking environment across multiple Availability Zones, demonstrating standard enterprise cloud design patterns. 

This project is tailored specifically for **Cloud Engineer, Cloud Solutions Architect, Network Engineer, and Cloud Security Engineer** professional portfolios.

---

## 🏗️ Architecture Diagram

The diagram below represents the logical structure of this architecture, detailing how traffic flows from the public Internet through layers of protection down to the isolated databases.

```mermaid
graph TD
    %% Define styles
    classDef internet fill:#1F2937,stroke:#3B82F6,stroke-width:2px,color:#fff;
    classDef public fill:#10B981,stroke:#047857,stroke-width:2px,color:#fff;
    classDef private fill:#F59E0B,stroke:#D97706,stroke-width:2px,color:#fff;
    classDef database fill:#EF4444,stroke:#B91C1C,stroke-width:2px,color:#fff;
    classDef security fill:#8B5CF6,stroke:#6D28D9,stroke-width:2px,color:#fff;

    %% Elements
    User((User on Internet)):::internet -->|Port 80/443| ALB[Application Load Balancer]:::public
    
    subgraph VPC ["AWS VPC (10.0.0.0/16)"]
        subgraph AZ1 ["Availability Zone 1 (us-east-1a)"]
            subgraph PubSub1 ["Public Subnet (10.0.1.0/24)"]
                ALB_1[ALB Node 1]:::public
                Bastion[Bastion Host]:::public
                NAT1[NAT Gateway]:::public
            end
            subgraph AppSub1 ["Private App Subnet (10.0.10.0/24)"]
                App1[App Server 1]:::private
            end
            subgraph DBSub1 ["Private DB Subnet (10.0.20.0/24)"]
                DB1[(Database 1)]:::database
            end
        end

        subgraph AZ2 ["Availability Zone 2 (us-east-1b)"]
            subgraph PubSub2 ["Public Subnet (10.0.2.0/24)"]
                ALB_2[ALB Node 2]:::public
            end
            subgraph AppSub2 ["Private App Subnet (10.0.11.0/24)"]
                App2[App Server 2]:::private
            end
            subgraph DBSub2 ["Private DB Subnet (10.0.21.0/24)"]
                DB2[(Database 2)]:::database
            end
        end
    end

    %% Network flows
    ALB -->|Route traffic| App1
    ALB -->|Route traffic| App2
    
    %% Administration and NAT
    Bastion -->|SSH Administration| App1
    Bastion -->|SSH Administration| App2
    
    App1 -->|Access internet for updates| NAT1
    App2 -->|Access internet for updates| NAT1
    
    NAT1 -->|Egress traffic| IGW[Internet Gateway]:::internet
    ALB_1 & ALB_2 -->|External Entry| IGW
    
    %% DB Access
    App1 -->|Read/Write Query| DB1
    App2 -->|Read/Write Query| DB2

    %% Styling headers
    style VPC fill:none,stroke:#4B5563,stroke-width:2px,stroke-dasharray: 5 5;
    style AZ1 fill:rgba(31, 41, 55, 0.4),stroke:#4B5563,stroke-width:1px;
    style AZ2 fill:rgba(31, 41, 55, 0.4),stroke:#4B5563,stroke-width:1px;
```

---

## 🛣️ Network Routing and Security Layout

The network uses three distinct route tables to control traffic propagation. Subnets enforce isolation via stateless Network Access Control Lists (NACLs) at the boundaries and stateful Security Groups (SGs) at the resource level.

```mermaid
graph LR
    %% Style rules
    classDef publicRoute fill:#10B981,stroke:#047857,stroke-width:1px,color:#fff;
    classDef privateRoute fill:#F59E0B,stroke:#D97706,stroke-width:1px,color:#fff;
    classDef dbRoute fill:#EF4444,stroke:#B91C1C,stroke-width:1px,color:#fff;

    %% Diagram Nodes
    PublicRT[Public Route Table]:::publicRoute -->|0.0.0.0/0| IGW[Internet Gateway]
    PrivateRT[Private Route Table]:::privateRoute -->|0.0.0.0/0| NATGW[NAT Gateway]
    DatabaseRT[Database Route Table]:::dbRoute -->|No Outbound route| Isolated[Local VPC Only]

    PublicSubnets[Public Subnets] -->|Associated with| PublicRT
    AppSubnets[Private App Subnets] -->|Associated with| PrivateRT
    DBSubnets[Private DB Subnets] -->|Associated with| DatabaseRT
```

### Key Security Implementations:
1. **SSM Session Manager Capable**: App servers run inside private subnets with **no public IP addresses**. Admin access can be accomplished via SSH key forwarding through the Bastion or securely using AWS SSM Session Manager (no open inbound ports required).
2. **Stateful Ingress Isolation**:
   - The **ALB** accepts traffic on port 80/443 from `0.0.0.0/0`.
   - The **App Tier** only accepts traffic on port 80 from the ALB's security group, and port 22 from the Bastion's security group.
   - The **Database Tier** only accepts port 3306/5432 traffic from the App Tier's security group.
3. **Stateless Perimeter Defense**: Subnet boundaries are protected by NACLs that drop unauthorized traffic before it reaches security groups.
4. **VPC Flow Logs**: Captures all IP traffic traversing the VPC and streams to CloudWatch for analysis and security auditing.

---

## 📁 Repository Structure

```text
d:/AWS VPC project/
├── docs/
│   ├── ARCHITECTURE_DESIGN.md   # Deep-dive security and traffic flow breakdown
│   ├── DEPLOYMENT_GUIDE.md     # Step-by-step setup, verification, and teardown
│   ├── INTERVIEW_PREP.md       # Q&A for architectural / engineering interviews
│   └── RESUME_BULLETS.md       # Optimized resume points for cloud/security roles
├── scripts/
│   ├── user_data.sh            # Bootstrap application, metadata UI, and CloudWatch agent
│   ├── mock_local_server.py    # Local ALB & multi-AZ instance routing simulator
│   ├── cleanup.sh              # Unix teardown automation script
│   └── cleanup.ps1             # Windows PowerShell teardown automation script
├── provider.tf                 # Terraform provider configuration
├── variables.tf                # Variable declarations & defaults
├── outputs.tf                  # Infrastructure outputs
├── terraform.tfvars            # User parameter overrides
├── vpc.tf                      # Core VPC, Subnets, Gateways, Route Tables, Flow Logs
├── security_groups.tf          # Stateful Security Group rules
├── nacls.tf                    # Stateless Network ACL configurations
├── iam.tf                      # IAM roles, policies, and instance profiles
├── ec2.tf                      # Bastion, ASG, Launch Templates, Scaling policy
├── alb.tf                      # ALB, Target Group, Listeners
└── cloudwatch.tf               # CloudWatch Logs, Alarms, and Dashboard
```

---

## 💰 Cost Optimization & Free-Tier Readiness

This architecture is optimized to prevent unexpected AWS charges. It utilizes **Free-Tier eligible** resources by default:

* **Compute**: Bastion and App servers default to `t2.micro` or `t3.micro` (free tier offers 750 hours/month of each).
* **Load Balancer**: A single Application Load Balancer is used.
* **NAT Gateway**: Configured to run a **single NAT Gateway** by default (`single_nat_gateway = true`), saving ~$32/month in idle charges compared to standard multi-AZ deployments. This parameter can be set to `false` for fully redundant production deployments.
* **Logging Retention**: Log groups are capped at **7 days retention** to avoid storage accumulation fees.
* **Auto-Tear Down**: Cleanup automation scripts are included in `/scripts` to instantly destroy the entire stack with a single command.

### Monthly Cost Estimation (AWS us-east-1)

| Resource | Count (Dev Mode) | Cost/Hour | Estimated Monthly Cost | Free Tier Eligible? |
|---|---|---|---|---|
| **VPC & IGW** | 1 | $0.00 | $0.00 | Yes (Always Free) |
| **EC2 (t2.micro)** | 3 (1 Bastion + 2 App) | $0.0116 | $0.00 (under 750h quota) | Yes (12 Months Free) |
| **NAT Gateway** | 1 | $0.045 | ~$32.40 (plus usage data) | No |
| **ALB (Application)** | 1 | $0.0225 | ~$16.20 (plus LCU usage) | Yes (15 LCUs free/month) |
| **CloudWatch Logs** | < 1 GB | N/A | $0.00 | Yes (5 GB free/month) |
| **Total (Dev Mode)** | | | **~$48.60** (Or $0.00 if using mock scripts) | **Highly Optimized** |

---

## 🖥️ Local ALB Simulation (Zero AWS Cost)

This repository includes a Python-based server that simulates the network routing behavior of the Application Load Balancer and the private Auto Scaling Group. This allows you to preview the application and test load balancing without deploying to a live AWS account.

1. **Start the local simulation**:
   ```bash
   python scripts/mock_local_server.py
   ```
2. **Open your web browser** and navigate to:
   ```text
   http://localhost:8081
   ```
3. **Simulate requests**: Click the **"Simulate Next Load Balancer Hit"** button to watch the Round-Robin traffic router alternate requests between simulated EC2 instance `i-0a1b2c3d4e5f6789a` in `us-east-1a` and `i-0987654321fedcba0` in `us-east-1b`.

---

## ⚡ Quick Start

### Prerequisites
1. [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) installed.
2. [AWS CLI](https://aws.amazon.com/cli/) installed and configured with appropriate credentials.
3. Access permissions to provision VPCs, EC2s, ALBs, and CloudWatch.

### Step-by-Step Deployment
Detailed guide is located in [docs/DEPLOYMENT_GUIDE.md](file:///d:/AWS%20VPC%20project/docs/DEPLOYMENT_GUIDE.md).

```bash
# 1. Clone/Navigate to the project directory
cd "d:\AWS VPC project"

# 2. Review or update parameters in terraform.tfvars
# E.g. Add your public IP to restrict Bastion access
# bastion_allowed_cidr = "203.0.113.5/32"

# 3. Initialize Terraform
terraform init

# 4. Generate and inspect the execution plan
terraform plan

# 5. Provision the resources on AWS
terraform apply -auto-approve
```

After provision completes, copy the `alb_dns_name` output and paste it into your browser to see the live application dashboard showing the instance ID, private IP, and Availability Zone of the node handling your request.

---

## 🛡️ Resource Cleanup (Avoiding Charges)

Once you are done testing, ensure you clean up your AWS account immediately.

**On Linux/macOS:**
```bash
chmod +x scripts/cleanup.sh
./scripts/cleanup.sh
```

**On Windows (PowerShell):**
```powershell
.\scripts\cleanup.ps1
```
*(Alternatively, you can run `terraform destroy -auto-approve` directly in the root directory)*
