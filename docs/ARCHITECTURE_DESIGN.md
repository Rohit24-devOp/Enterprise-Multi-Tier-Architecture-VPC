# Architecture Design Document

## Enterprise Multi-Tier AWS Network Architecture

This document provides a deep-dive technical overview of the network, security, and monitoring design patterns implemented in this infrastructure.

---

## 1. Network Subnet Design

The architecture partitions the VPC CIDR block (`10.0.0.0/16`) into six subnets distributed symmetrically across two Availability Zones (AZs). This ensures high availability (HA) and tier-based physical/logical isolation of workloads.

| Subnet Name | CIDR Block | AZ | Access Level | Primary Function |
|---|---|---|---|---|
| **Public Subnet AZ1** | `10.0.1.0/24` | us-east-1a | Public (IGW) | ALB Nodes, Bastion Host, NAT Gateway |
| **Public Subnet AZ2** | `10.0.2.0/24` | us-east-1b | Public (IGW) | ALB Nodes |
| **Private App Subnet AZ1** | `10.0.10.0/24` | us-east-1a | Private (NAT GW) | Application Servers (Auto Scaling Group) |
| **Private App Subnet AZ2** | `10.0.11.0/24` | us-east-1b | Private (NAT GW) | Application Servers (Auto Scaling Group) |
| **Private DB Subnet AZ1** | `10.0.20.0/24` | us-east-1a | Isolated | Database Instances (MySQL / Postgres) |
| **Private DB Subnet AZ2** | `10.0.21.0/24` | us-east-1b | Isolated | Database Instances (MySQL / Postgres) |

---

## 2. Routing Infrastructure

Traffic routing is strictly controlled using independent route tables associated with specific subnet categories.

### A. Public Route Table
Associated with **Public Subnets**. It contains a default route (`0.0.0.0/0`) targeting the **Internet Gateway (IGW)**. This allows public endpoints (ALB and Bastion) to communicate bi-directionally with the Internet.

### B. Private Route Table
Associated with **Private App Subnets**. It routes outbound internet-bound traffic (`0.0.0.0/0`) through a **NAT Gateway** located in a public subnet. This allows instances in private subnets to pull software packages, register with AWS Systems Manager (SSM), and upload CloudWatch logs, while blocking inbound connections initiated from the Internet.

### C. Database Route Table
Associated with **Private Database Subnets**. This route table **lacks a route to the Internet** (neither IGW nor NAT GW are targetable). Communication is strictly constrained within the VPC CIDR block, ensuring databases are mathematically insulated from external exposure.

---

## 3. Stateful Defense: Security Groups

Security groups operate at the virtual network interface (ENI) level, serving as stateful host firewalls.

### Security Group Ingress / Egress Blueprint

```
       [ Internet ]
            | (TCP 80/443)
            v
     +--------------+
     |   ALB SG     |
     +--------------+
            | (TCP 80)
            v
     +--------------+ <----- (TCP 22) ----- +--------------+
     |   App SG     |                       |  Bastion SG  | <--- (TCP 22) --- [ Admin IP ]
     +--------------+                       +--------------+
            | (TCP 3306 / 5432)
            v
     +--------------+
     |   DB SG      |
     +--------------+
```

1. **Application Load Balancer (ALB) Security Group**
   * **Ingress**: Allows TCP ports `80` (HTTP) and `443` (HTTPS) from any source (`0.0.0.0/0`).
   * **Egress**: Restricted to only allow TCP port `80` to the Application security group.
2. **Bastion Host Security Group**
   * **Ingress**: Restricts SSH (TCP port `22`) to a specified administrative IP address (`var.bastion_allowed_cidr`).
   * **Egress**: Restricted to only allow SSH traffic (TCP port `22`) to the Application security group.
3. **Application Instances Security Group**
   * **Ingress**:
     * TCP port `80` allowed only when originating from the **ALB Security Group** ID.
     * TCP port `22` allowed only when originating from the **Bastion Security Group** ID.
   * **Egress**:
     * Allowed outbound to `0.0.0.0/0` to enable outbound software updates via the NAT Gateway, SSM agent endpoints, and CloudWatch log streams.
4. **Database Security Group**
   * **Ingress**: TCP port `3306` (MySQL) or `5432` (Postgres) allowed only when originating from the **Application Security Group** ID.
   * **Egress**: No egress rules (closed-loop design), maximizing data exfiltration security.

---

## 4. Stateless Defense: Network ACLs (NACLs)

Network Access Control Lists act as stateless firewalls at the subnet boundaries, providing a second layer of defense in depth.

### A. Public Subnet NACL
* **Inbound**:
  * Rule 100: Allow HTTP (80) from anywhere.
  * Rule 110: Allow HTTPS (443) from anywhere.
  * Rule 120: Allow SSH (22) from administrative sources.
  * Rule 130: Allow Ephemeral ports (`1024-65535`) from anywhere (essential to receive return traffic from Internet connections initiated by resources in the public subnet, e.g., NAT Gateway requests).
* **Outbound**:
  * Rule 100: Allow all traffic (`0.0.0.0/0`) to allow routing internet responses and NAT Gateway egress traffic.

### B. Private App Subnet NACL
* **Inbound**:
  * Rule 100: Allow HTTP (80) from the VPC CIDR (relays traffic from ALB nodes).
  * Rule 110: Allow SSH (22) from the VPC CIDR (relays management traffic from Bastion).
  * Rule 120: Allow Ephemeral ports (`1024-65535`) from anywhere (required to receive return packets for outbound NAT Gateway requests like software updates).
* **Outbound**:
  * Rule 100: Allow all traffic outbound (to query databases, publish CloudWatch agent metrics/logs, and communicate with SSM).

### C. Database Subnet NACL
* **Inbound**:
  * Rule 100/110: Allow DB traffic (3306/5432) from the App Subnet CIDR block (`10.0.10.0/23`).
  * Rule 120: Allow Ephemeral ports (`1024-65535`) from the App Subnet CIDR block (for database driver control channel packets).
* **Outbound**:
  * Rule 100: Allow return traffic to Ephemeral ports (`1024-65535`) restricted to the App Subnet CIDR block (`10.0.10.0/23`). This allows databases to send query results back to the application servers. All other traffic is implicitly denied.

---

## 5. Monitoring & Audit Controls

### A. VPC Flow Logs
VPC Flow Logs capture raw metadata of IP packets traversing the VPC interface. The configuration captures `ALL` traffic types, shipping them directly to a CloudWatch log group. This allows security operations to perform network forensic analysis and identify unauthorized traversal attempts.

### B. Host Metrics & Logging
Bootstrapped EC2 instances utilize the unified **AWS CloudWatch Agent** to collect host-level metrics that hypervisors cannot see:
* **Memory Utilization**: Captured using the `mem_used_percent` metric and displayed on the custom dashboard.
* **Apache Log Streams**: Apache access logs (`/var/log/httpd/access_log`) and error logs (`/var/log/httpd/error_log`) are streamed directly to CloudWatch. This aggregates application telemetry for inspection.

### C. CloudWatch Alarms
* **ASG High CPU**: Triggers scale-out or alerts if the average cluster CPU exceeds `80%`.
* **ALB Unhealthy Hosts**: Raises immediate alerts if the target group reports any hosts failing health check constraints.
* **ALB Latency**: Warns if the average host response latency exceeds `1.0 second`, indicating database bottlenecking or application lockups.
