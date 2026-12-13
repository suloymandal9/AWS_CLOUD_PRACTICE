# Task-028: Test Load Distribution by Stopping One EC2 Instance

## Objective

Test the failover capability of an AWS Application Load Balancer (ALB) by stopping one EC2 instance and verifying that the ALB automatically forwards incoming traffic to the remaining healthy EC2 instance.

## AWS Services Used

- Amazon EC2
- Application Load Balancer (ALB)
- Target Groups
- Security Groups
- Apache HTTP Server

## Environment Details

| Configuration | Value |
|---|---|
| AWS Region | US East (N. Virginia) – `us-east-1` |
| Load Balancer | `ALB-Task28` |
| Load Balancer Type | Application Load Balancer |
| Target Group | `ALB-Task28-TG` |
| Listener | HTTP – Port 80 |
| Target Protocol | HTTP |
| Target Port | 80 |
| Health Check Path | `/` |
| Server 1 | `ALB-Server-1` |
| Server 2 | `ALB-Server-2` |

## Step 1: Launch Two EC2 Instances

Created two Amazon Linux 2023 EC2 instances in different Availability Zones.

- Server 1: `ALB-Server-1`
- Server 2: `ALB-Server-2`

Both instances were launched in the same VPC but in different Availability Zones to improve availability.

## Step 2: Install and Configure Apache HTTP Server

Installed Apache HTTP Server on both EC2 instances.

### Server 1

Connected to Server 1 using SSH and executed:

**Update packages:**

```bash
sudo dnf update -y
```

**Install Apache:**

```bash
sudo dnf install httpd -y
```

**Start Apache and enable it after reboot:**

```bash
sudo systemctl enable --now httpd
```

**Create a unique webpage:**

```bash
echo "<h1>Welcome to ALB Server 1</h1>" | sudo tee /var/www/html/index.html
```

**Verify Apache:**

```bash
sudo systemctl status httpd
```

**Test locally:**

```bash
curl http://localhost
```

### Server 2

Executed the same Apache installation and configuration commands on Server 2.

Created a different webpage:

```bash
echo "<h1>Welcome to ALB Server 2</h1>" | sudo tee /var/www/html/index.html
```

Different webpage messages helped identify which EC2 instance was responding to requests.

## Step 3: Configure Security Groups

Created two separate security groups.

### 1. ALB-Task28-SG

Attached this security group to the Application Load Balancer.

| Type | Port | Source |
|---|---|---|
| HTTP | 80 | Anywhere IPv4 (`0.0.0.0/0`) |

**Purpose:** Allows users from the internet to access the ALB through HTTP port 80.

### 2. EC2-Task28-SG

Attached this security group to both EC2 instances.

| Type | Port | Source |
|---|---|---|
| SSH | 22 | My IP |
| HTTP | 80 | `ALB-Task28-SG` |

**Purpose:** Allows HTTP traffic from the ALB security group to reach the backend EC2 instances.

This configuration restricts direct public HTTP access to the backend servers through this security group.

## Step 4: Create Target Group

Created a target group named `ALB-Task28-TG`.

Configuration:

- Target type: Instances
- Protocol: HTTP
- Port: 80
- VPC: Same VPC as EC2 instances
- Health check protocol: HTTP
- Health check path: `/`

Registered both EC2 instances:

1. `ALB-Server-1`
2. `ALB-Server-2`

Waited for both registered targets to become Healthy.

## Step 5: Create Application Load Balancer

Created an Application Load Balancer named `ALB-Task28`.

Configuration:

| Setting | Value |
|---|---|
| Load Balancer Type | Application Load Balancer |
| Scheme | Internet-facing |
| IP Address Type | IPv4 |
| VPC | Same VPC as EC2 instances |
| Availability Zones | Both EC2 instance AZs |
| Security Group | `ALB-Task28-SG` |

Configured the listener:

| Listener | Action |
|---|---|
| HTTP : 80 | Forward to `ALB-Task28-TG` |

Waited until the ALB state became Active.

## Step 6: Verify Normal Traffic Distribution

Copied the DNS name from the ALB details page.

Opened the following URL in a browser:

```text
http://<ALB-DNS-NAME>
```

Refreshed the browser multiple times and verified that both EC2 instances were responding.

**Server 1 response:**

```text
Welcome to ALB Server 1
```

**Server 2 response:**

```text
Welcome to ALB Server 2
```

This confirmed that both registered targets were receiving traffic through the ALB.

## Step 7: Stop One EC2 Instance

To simulate an instance failure:

1. Opened EC2 → Instances.
2. Selected `ALB-Server-1`.
3. Selected Instance state → Stop instance.
4. Confirmed the stop operation.

**Important:** Stopped the instance instead of terminating it because it was needed for the failover practical.

## Step 8: Verify ALB Health Checks and Failover

Opened:

EC2 → Target Groups → `ALB-Task28-TG` → Targets.

Waited for the health check status to update.

Expected status:

| EC2 Instance | Expected Status |
|---|---|
| ALB-Server-1 | Unhealthy |
| ALB-Server-2 | Healthy |

The stopped instance became unavailable, while Server 2 remained healthy.

## Step 9: Verify Traffic After Stopping Server 1

Opened the same ALB DNS name in the browser:

```text
http://<ALB-DNS-NAME>
```

Refreshed the browser multiple times.

**Observed response:**

```text
Welcome to ALB Server 2
```

The application remained accessible through the same ALB DNS name even after Server 1 was stopped.

This verified that the ALB stopped routing new requests to the unhealthy target and continued forwarding traffic to the remaining healthy target.

## Architecture / Traffic Flow

### Before Stopping Server 1

```text
              Internet / Browser
                      |
                      v
             Application Load Balancer
                   ALB-Task28
                      |
                      v
              Target Group
              ALB-Task28-TG
                      |
              +-------+-------+
              |               |
              v               v
          Server 1         Server 2
          Healthy          Healthy
              |               |
              v               v
          Apache HTTP     Apache HTTP
          Server : 80     Server : 80
```

### After Stopping Server 1

```text
              Internet / Browser
                      |
                      v
             Application Load Balancer
                   ALB-Task28
                      |
                      v
              Target Group
              ALB-Task28-TG
                      |
              +-------+-------+
              |               |
              v               v
          Server 1         Server 2
          Unhealthy        Healthy
              X               |
                              v
                         Apache HTTP
                         Server : 80
                              |
                              v
                       Server 2 Web Page
```

## Key Learnings

1. ALB continuously monitors registered targets using health checks.
2. An unhealthy target does not receive new requests through normal ALB routing.
3. ALB continues forwarding requests to healthy targets.
4. Health checks improve application availability.
5. Multiple EC2 instances in different Availability Zones help improve fault tolerance.
6. The ALB DNS name remains the common endpoint even when an individual EC2 instance becomes unavailable.
7. Stopping an EC2 instance is a useful way to simulate instance failure during testing.

## Interview Questions and Answers

**Q1. What happens when one EC2 instance behind an ALB stops working?**

The ALB health check detects that the target is unhealthy. It stops routing new requests to that target and forwards traffic to the remaining healthy targets.

**Q2. What is an ALB Health Check?**

A health check periodically sends requests to registered targets to determine whether they are healthy and able to handle traffic.

**Q3. What happens if one target becomes unhealthy?**

The ALB removes the unhealthy target from normal traffic routing while healthy targets continue handling requests.

**Q4. Why do we use multiple Availability Zones?**

Using multiple Availability Zones improves application availability and reduces the impact of an issue affecting a single Availability Zone.

**Q5. Does the ALB DNS name change when one EC2 instance stops?**

No. The ALB DNS name remains the same. The ALB manages traffic routing internally.

**Q6. What is the difference between High Availability and Fault Tolerance?**

High Availability focuses on keeping an application accessible with minimal downtime. Fault Tolerance focuses on continuing operation despite component failures.

**Q7. How can you test load balancer failover practically?**

Register two EC2 instances in a target group, verify both are healthy, stop one instance, wait for its health status to change, and test whether the remaining healthy instance continues serving requests.

## Final Result

Successfully tested Application Load Balancer failover by stopping one EC2 instance.

Verified that:

- Both EC2 instances initially received traffic.
- Server 1 was stopped to simulate an instance failure.
- ALB detected the unhealthy target through health checks.
- Server 2 continued handling incoming traffic.
- The application remained accessible using the same ALB DNS name.

