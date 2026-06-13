# Interview Preparation Guide

This guide compiles common technical interview questions related to the AWS networking, security, and infrastructure choices implemented in this project. Use this resource to prepare for Cloud Engineer, Security Architect, and Network Engineering interviews.

---

## 🌐 Section 1: AWS VPC Networking & Routing

### Q1: Why did you partition the VPC into Public, Private, and Database subnets?
**Answer:**
Partitioning subnets enforces **defense-in-depth** at the networking level. 
* **Public Subnets** host public-facing resources like the Application Load Balancer and Bastion Host. They have direct routing to the Internet Gateway.
* **Private App Subnets** host the business logic (EC2 app instances). They cannot receive direct internet connections, protecting them from automated network scans and direct attacks. They can initiate outbound traffic through the NAT Gateway to fetch updates.
* **Private Database Subnets** are completely isolated. They have no routes to the internet (no IGW, no NAT GW). This ensures that database records cannot be exfiltrated directly to the internet, and databases can only communicate with the app tier.

### Q2: What is the difference between a NAT Gateway and an Internet Gateway?
**Answer:**
* **Internet Gateway (IGW)** is a horizontally scaled, redundant, and highly available VPC component that allows communication between instances in your VPC and the internet. It supports both inbound and outbound bi-directional IPv4/IPv6 connections.
* **NAT Gateway (Network Address Translation)** is a managed service that allows instances in a private subnet to connect to services outside your VPC (e.g., for system patches), but prevents external services from initiating a connection with those instances. It supports only outbound-initiated traffic.

### Q3: In this project, you made the NAT Gateway architecture configurable via `single_nat_gateway`. What are the trade-offs of using one vs. multiple NAT Gateways in production?
**Answer:**
* **Cost (Single NAT GW)**: A NAT Gateway carries an hourly provisioning cost (~$0.045/hour in `us-east-1` or ~$32/month) plus data processing fees. Running a single NAT Gateway is highly cost-efficient for staging, dev, or testing.
* **Availability & Fault Tolerance (Multi-AZ NAT GW)**: In production, running a single NAT Gateway represents a **Single Point of Failure (SPOF)**. If the Availability Zone containing the NAT Gateway goes down, private subnets in all other AZs lose their outbound internet connection. For true high availability, you must deploy one NAT Gateway per AZ and route each private subnet's default route to the local AZ's NAT Gateway.

### Q4: Why is a database route table kept separate from a private application route table?
**Answer:**
Separate route tables allow granular routing controls. The private application route table requires a default route (`0.0.0.0/0`) mapping to the NAT Gateway so the application nodes can retrieve updates and communicate with external APIs. The database route table requires no such access and should have no route to `0.0.0.0/0` (only local routing within the VPC). Keeping them separate ensures that database instances cannot be forced or configured to make outbound calls to external malicious endpoints.

---

## 🔒 Section 2: Cloud Security & Access Control

### Q5: What is the difference between a Security Group and a Network ACL (NACL)?
**Answer:**

| Feature | Security Group | Network ACL (NACL) |
|---|---|---|
| **Level** | Operates at the Instance/ENI level. | Operates at the Subnet boundary level. |
| **Statefulness** | **Stateful**: Return traffic is automatically allowed regardless of ingress rules. | **Stateless**: Return traffic must be explicitly allowed via egress rules. |
| **Rules Support** | Supports **Allow** rules only (deny is implicit). | Supports **Allow** and **Deny** rules (evaluated numerically). |
| **Order of Evaluation** | Evaluates all rules before deciding to permit traffic. | Evaluates rules in chronological order (lowest number first). |

### Q6: Why did you specify ephemeral ports (1024-65535) in your NACL configuration?
**Answer:**
Because NACLs are stateless, they do not remember connection states. When an instance inside a subnet initiates a connection (e.g., an App server downloads a library from the internet via the NAT Gateway), the return packets from the internet are sent back to a random port chosen from the client's ephemeral port range (typically `1024-65535`). If the inbound NACL rules do not explicitly allow TCP traffic on these ephemeral ports, the return packets will be dropped at the subnet boundary, and the connection will time out.

### Q7: What is IMDSv2, and why did you enforce it in your EC2 launch templates?
**Answer:**
**Instance Metadata Service Version 2 (IMDSv2)** is an enhancement to EC2 instance security. Unlike IMDSv1, which utilizes a simple request/response mechanism, IMDSv2 uses a **session-oriented** flow requiring a token. To fetch metadata, a client must first execute a PUT request to retrieve a cryptographically secure token, which it then passes in subsequent HTTP headers. 
This protects against:
* **Server-Side Request Forgery (SSRF)** vulnerabilities where an attacker tricks a web application into making GET requests to `http://169.254.169.254/`.
* Open reverse proxies.
* Misconfigured firewalls.

### Q8: What are the security benefits of using AWS Systems Manager (SSM) Session Manager over a traditional Bastion Host with SSH?
**Answer:**
SSM Session Manager offers several major security improvements over traditional Bastion-based SSH access:
1. **Zero Open Ports**: SSM Session Manager requires **no inbound ports** (such as TCP 22) to be open in Security Groups or NACLs. The SSM Agent installed on the EC2 instance establishes an outbound connection to the Systems Manager service endpoint.
2. **No Key Management**: Administrators do not need to distribute, rotate, or manage physical PEM keys. Authentication is handled entirely by AWS IAM.
3. **Auditing & Logging**: Every session and individual commands executed can be logged and recorded directly to AWS CloudTrail or Amazon S3/CloudWatch logs, providing a complete audit trail.

---

## 📊 Section 3: Monitoring & Operations

### Q9: Standard EC2 hypervisor metrics include CPU, Disk Read/Write, and Network traffic. How did you capture Memory Utilization in your CloudWatch Dashboard?
**Answer:**
Memory utilization is operating-system-level metrics that hypervisors cannot see. To capture memory metrics, we installed the **unified AWS CloudWatch Agent** on our bootstrapped EC2 instances. The agent reads host OS memory stats and publishes them as custom metrics (`mem_used_percent`) to CloudWatch under the `CWAgent` namespace. We then referenced this custom metric namespace inside our dashboard widgets.

### Q10: How do you design an Auto Scaling Group to prevent "flapping" (rapid scaling up and down)?
**Answer:**
Flapping occurs when a scaling action triggers conditions that immediately satisfy the opposite scaling action. To prevent this, we implement:
1. **Target Tracking Scaling Policies**: Target tracking (e.g. maintaining average CPU at 75%) automatically calculates scale-in and scale-out thresholds.
2. **Cooldown Periods / Warm-up Times**: The ASG includes a cooldown period (e.g., 300 seconds) during which it will not perform another scaling activity. This gives newly launched instances time to register with the ALB, boot, load applications, and lower the average cluster metrics before another scaling action is evaluated.
