I have kept the content unchanged and formatted it as a `README.md` file.

Save the following as:

```text
README.md
```

```markdown
# AWS Systems Manager and Session Manager

## What is AWS Systems Manager?

Think of **AWS Systems Manager (SSM)** as a **remote management service** for your AWS resources. **Session Manager** is one feature inside Systems Manager.

Systems Manager allows you to manage EC2 instances and other AWS resources from the AWS Console or AWS CLI.

Without Systems Manager, to manage an EC2 instance you typically need:

- Open port **22** (SSH) for Linux
- Open port **3389** (RDP) for Windows
- A key pair or Windows password
- A public IP or VPN/bastion host

With Systems Manager, none of those are required.

---

## AWS Systems Manager Components

```

AWS Systems Manager (SSM)
│
├── Session Manager      ← Remote shell (SSH/RDP alternative)
├── Run Command          ← Execute commands remotely
├── Patch Manager        ← Install OS patches
├── Parameter Store      ← Store configuration and secrets
├── Automation           ← Run automated operational tasks
├── Inventory            ← Collect software and system information
└── State Manager        ← Keep instances in a desired configuration

```

---

# What is Session Manager?

**Session Manager** is a feature of AWS Systems Manager that provides an interactive shell session to an EC2 instance.

Instead of connecting using SSH:

```

Your Laptop
|
| SSH (Port 22)
|
EC2 Instance

```

Session Manager works like:

```

Your Browser / AWS CLI
|
|
v
AWS Systems Manager Service
|
|
v
SSM Agent
|
|
v
Linux Shell

```

With Session Manager:

- No SSH server exposure is required.
- No inbound security group rule is needed.
- No public IP is required.
- No SSH key pair is required.

---

# How Session Manager Works

## Step 1 — SSM Agent runs on the instance

The EC2 instance runs:

```

amazon-ssm-agent

````

Most AWS Linux AMIs already include this agent.

You can check the status:

```bash
sudo systemctl status amazon-ssm-agent
````

The SSM agent communicates between the EC2 instance and AWS Systems Manager.

---

## Step 2 — IAM Role provides permissions

The EC2 instance requires an IAM role.

Example:

```
EC2-SSM-Role
```

The role contains:

```
AmazonSSMManagedInstanceCore
```

This policy gives the SSM agent permission to communicate with AWS Systems Manager.

The EC2 instance receives temporary credentials from the Instance Metadata Service:

```
http://169.254.169.254/latest/meta-data/iam/security-credentials/
```

The SSM agent uses these credentials to authenticate with AWS.

---

## Step 3 — Instance registers with Systems Manager

The SSM agent connects to AWS and registers the instance.

The flow:

```
EC2 Instance
     |
     |
SSM Agent
     |
     |
AWS Systems Manager
```

AWS identifies the instance and shows it as:

```
Managed Instance
```

---

## Step 4 — User starts a Session

When you click:

```
EC2 Console
    |
    |
Connect
    |
    |
Session Manager
```

The connection flow is:

```
AWS Console
      |
      |
Systems Manager
      |
      |
SSM Agent
      |
      |
Bash Shell
```

Your commands are transmitted through this encrypted session.

---

# What Protocol Does Session Manager Use?

Session Manager does **not use SSH**.

It uses:

* HTTPS
* TLS encryption
* WebSocket communication

Communication happens over:

```
TCP Port 443
```

The connection looks like:

```
EC2 Instance

SSM Agent
    |
    |
HTTPS (443)
    |
    |
AWS Systems Manager
```

The instance creates an outbound connection to AWS.

No inbound connection is required.

---

# Services Used by Session Manager

Session Manager communicates using these AWS endpoints:

## Systems Manager

```
ssm
```

Used for:

* Instance registration
* Management operations
* Agent communication

---

## EC2 Messages

```
ec2messages
```

Used for:

* Sending and receiving SSM messages

---

## SSM Messages

```
ssmmessages
```

Used for:

* Session channels
* Interactive shell communication

---

# Why Session Manager is More Secure Than SSH

Traditional SSH:

```
Internet
   |
   |
Port 22 Open
   |
   |
EC2 Instance
```

Problems:

* Port scanning
* Brute-force attempts
* SSH key management
* Public exposure

---

Session Manager:

```
EC2 Instance
      |
      |
Outbound HTTPS 443
      |
      |
AWS Systems Manager
```

Advantages:

* No inbound ports
* No public IP required
* IAM-based access control
* CloudTrail auditing
* Centralized access management

---

# Complete Session Manager Flow

```
              User
                |
                |
          AWS Console / CLI
                |
                |
        AWS Systems Manager
                |
                |
          HTTPS + TLS
                |
                |
          SSM Agent
                |
                |
          EC2 Instance
                |
                |
          Linux Shell
```

---

# Required Components

For Session Manager to work:

## 1. SSM Agent

Running on the EC2 instance.

Example:

```
amazon-ssm-agent
```

---

## 2. IAM Instance Role

Attached to EC2:

```
EC2-SSM-Role
```

Policy:

```
AmazonSSMManagedInstanceCore
```

---

## 3. Network Connectivity

The instance must reach AWS Systems Manager.

Options:

* NAT Gateway for private instances
* Internet Gateway for public instances
* VPC Endpoints:

  * ssm
  * ec2messages
  * ssmmessages

---

# Summary

AWS Systems Manager is an AWS service used to manage EC2 instances and infrastructure.

Session Manager is a feature of Systems Manager that provides secure shell access without SSH.

It works using:

* SSM Agent installed on the instance
* IAM role permissions
* HTTPS/TLS communication
* TCP port 443
* AWS Systems Manager backend services

The main benefit is secure management of private EC2 instances without opening inbound SSH access.

```
```
