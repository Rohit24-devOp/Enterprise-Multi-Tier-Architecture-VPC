# Deployment and Verification Guide

This guide provides step-by-step instructions for deploying, validating, and tearing down the Enterprise Multi-Tier AWS Network Architecture.

---

## 🛠️ Prerequisites

Before launching the deployment, ensure the following tools are installed and configured on your local workstation:

1. **AWS CLI** configured with administrator-level credentials:
   * [Install AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
   * Configure credentials by running `aws configure` and inputting your access keys and preferred default region (e.g. `us-east-1`).
2. **Terraform CLI** (v1.5.0 or newer):
   * [Download Terraform](https://developer.hashicorp.com/terraform/downloads)
3. An active **AWS Account** with permissions to create:
   * VPC, Subnets, Route Tables, Internet Gateways, NAT Gateways, Elastic IPs.
   * EC2 Instances, Launch Templates, Auto Scaling Groups, Load Balancers.
   * IAM Roles, Policies, Instance Profiles.
   * CloudWatch Log Groups, Alarms, and Dashboards.

---

## 🚀 Step 1: Configuration

1. Open a terminal and navigate to the project directory:
   ```bash
   cd "d:\AWS VPC project"
   ```
2. Open the [terraform.tfvars](file:///d:/AWS%20VPC%20project/terraform.tfvars) file.
3. (Optional) Restrict Bastion SSH access to your workstation's public IP address. Retrieve your IP via `curl https://checkip.amazonaws.com` and update:
   ```hcl
   bastion_allowed_cidr = "YOUR_PUBLIC_IP/32"
   ```
4. Verify the `single_nat_gateway` flag is set to `true`. This utilizes a single NAT Gateway across both availability zones to stay cost-optimized. For fully redundant testing, toggle to `false`.

---

## 💻 Step 2: Provisioning with Terraform

Run the following commands in sequence:

```bash
# 1. Initialize Terraform (downloads AWS provider plugins)
terraform init

# 2. Validate configuration files syntax
terraform validate

# 3. Create an execution plan and inspect resources to be provisioned
terraform plan -out=tfplan.binary

# 4. Apply the configuration to build resources in your AWS account
terraform apply tfplan.binary
```

*Note: Provisioning the NAT Gateway and Load Balancer may take 3 to 5 minutes to fully initialize and transition to the `active` state.*

---

## 🔍 Step 3: Verification Procedures

Once Terraform finishes provisioning, it will output the ALB DNS Name and Bastion Public IP. Use these details to execute the verification steps:

### A. Web Server Verification
1. Copy the `alb_dns_name` output value (e.g., `production-alb-123456789.us-east-1.elb.amazonaws.com`).
2. Paste the URL into your web browser.
3. You should see a dark-themed, glassmorphic landing page styled with the **Outfit** Google Font.
4. Refresh the page several times. Because the ALB distributes requests in round-robin fashion, you will see the **Instance ID**, **Private IP**, and **Availability Zone** alternate between the active instances running in the Private App Subnets.

### B. Secure Bastion Host Administration (SSH Key Forwarding)
To access the private instances via the public Bastion, use SSH key agent forwarding to avoid copying private keys onto the Bastion host.

**On Linux/macOS:**
```bash
# Start the SSH agent and add your private key
ssh-agent -s
ssh-add /path/to/your-key.pem

# SSH into the Bastion with agent forwarding (-A)
ssh -A ec2-user@BASTION_PUBLIC_IP

# Once inside the Bastion, connect directly to a Private App Instance
ssh ec2-user@PRIVATE_IP_OF_APP_SERVER
```

**On Windows (PowerShell):**
```powershell
# Start ssh-agent service
Start-Service ssh-agent
ssh-add C:\path\to\your-key.pem

# Connect to Bastion
ssh -A ec2-user@BASTION_PUBLIC_IP
```

### C. Secure Systems Manager (SSM) Session Manager (SSH-less Console)
Because we configured the IAM Instance Profile with `AmazonSSMManagedInstanceCore` and deployed the SSM agent in user-data, you can connect directly to the private app instances without using an SSH key or open ports.

1. Ensure the [AWS Systems Manager Session Manager Plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) is installed on your workstation.
2. Execute the SSM terminal command:
   ```bash
   aws ssm start-session --target INSTANCE_ID_OF_PRIVATE_APP_SERVER
   ```
3. This establishes an encrypted console connection without exposing Port 22.

### D. CloudWatch Telemetry and Alarms
1. Log in to your **AWS Console**.
2. Navigate to **CloudWatch** -> **Dashboards** and select `production-infrastructure-dashboard`.
3. You will see active widgets rendering metrics for CPU, Memory utilization (sent via CloudWatch Agent), Network IO, and ALB response latencies.
4. Navigate to **Alarms** to verify the three alarms (`high-cpu`, `unhealthy-hosts`, and `high-response-time`) are configured and monitoring.

---

## 🗑️ Step 4: Environment Teardown

To prevent incurring ongoing AWS charges for the NAT Gateway and ALB, destroy the environment immediately after validation.

**Automated Windows Cleanup (PowerShell):**
```powershell
.\scripts\cleanup.ps1
```

**Automated Linux/macOS Cleanup:**
```bash
chmod +x scripts/cleanup.sh
./scripts/cleanup.sh
```

**Manual Clean up (Direct Terraform command):**
```bash
terraform destroy -auto-approve
```
Confirm the output displays `Destroy complete! Resources: X destroyed.`
