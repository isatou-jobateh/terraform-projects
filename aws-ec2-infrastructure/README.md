# AWS EC2 Infrastructure (Terraform)

A Terraform configuration for a small, locked-down EC2 web server: an instance in an existing subnet, protected by a security group, with an encrypted disk and termination protection.

## 1. What I wanted to build

After learning how to create a VPC and subnets in my previous project, I wanted to move on to EC2 and learn how to set up a cloud server using Terraform.

I wanted to practise creating an EC2 instance, configuring its security group, restricting SSH access and enabling disk encryption. I also wanted to understand how termination protection works and how to make basic security decisions when setting up a server.


## 2. Why I wanted to learn this

I wanted to understand how EC2 instances work and what is needed to set up a basic server in AWS. I also wanted to learn more about security groups, SSH access, disk encryption and termination protection.

These are important parts of working with cloud servers, so I wanted to get some practical experience configuring them with Terraform.

## 3. What I researched and the alternatives I considered

- **Launching it from the AWS console.** Quick, but nothing is recorded and I can't review or repeat it.
- **Opening SSH to everyone (`0.0.0.0/0`) for convenience.** This is the easy option and the dangerous one, so I ruled it out.
- **Session Manager instead of SSH.** It avoids open ports entirely and is a better long-term answer, but the task asked for SSH from a configurable address, so I built that and noted Session Manager as an improvement.
- **Hardcoding an AMI ID.** AMI IDs differ by region and go out of date. A data source finds the newest Amazon Linux image instead.
- **Building a new VPC in this project.** I did that in Project 3, so here I take an existing VPC and subnet ID as variables.

I read the Terraform Registry pages for `aws_instance`, `aws_security_group`, the security group rule resources and the `aws_ami` data source.

## 4. Why I chose this solution

### What it builds

| Resource | Purpose |
|----------|---------|
| `aws_instance` | The server, using an Amazon Linux 2023 AMI |
| `aws_security_group` | The firewall around the instance |
| `aws_vpc_security_group_ingress_rule` (SSH) | Port 22, only from one configurable address |
| `aws_vpc_security_group_ingress_rule` (HTTP) | Port 80, open to the internet |
| `aws_vpc_security_group_egress_rule` | All outbound traffic, so the server can reach out |

The instance depends on the security group through its ID, so Terraform builds the security group first without needing `depends_on`.

### Security choices

- **SSH is restricted to one address.** The `ssh_ip` variable has no default, so someone has to choose a source on purpose. A `validation` block rejects `0.0.0.0/0`, so SSH can't be opened to the whole internet by accident.
- **HTTP is open on port 80.** It's a website, so the public needs to reach it. It's the only port open to everyone.
- **The root disk is encrypted.** Data on the volume is protected at rest.
- **Termination protection is on.** `disable_api_termination` stops the instance being deleted by accident. This also means `terraform destroy` fails until the protection is turned off, which is intended.
- **No credentials anywhere.** Credentials are only ever environment variables, and `terraform.tfvars`, state files and `.terraform/` are in `.gitignore`.
- **Outbound traffic is allowed explicitly.** Terraform removes AWS's default outbound rule, so I added one. Without it the server couldn't download updates.
- **Tags** on every resource record the project and environment.

### Finding the AMI

The `aws_ami` data source looks up the newest Amazon Linux 2023 image. That needs a live connection to AWS, which I don't have, so I made it switchable. The `use_ami_lookup` variable defaults to `true`, and when it's `false` the configuration uses a clearly labelled placeholder AMI ID instead. I used the placeholder for my plan. On a real account, leave the lookup on.

### Variables and outputs

| Variable | Default | Purpose |
|----------|---------|---------|
| `aws_region` | `eu-west-1` | Region used by the provider |
| `instance_type` | `t3.micro` | Size of the server |
| `vpc_id` | placeholder | Existing VPC to create the security group in |
| `subnet_id` | placeholder | Existing subnet for the instance |
| `ssh_ip` | none, required | The only address allowed to SSH, as a `/32` CIDR |
| `use_ami_lookup` | `true` | Look up the latest AMI, or use the placeholder |
| `ami_placeholder` | placeholder | AMI ID used when the lookup is off |
| `project_name` | `aws-ec2-infrastructure` | Used in tags |
| `environment` | `dev` | Used in tags |

The VPC and subnet IDs are example values in the right format, not real resources. Project 4 expects an existing VPC and subnet rather than creating them itself. These could come from Project 3 when the network is deployed.

Outputs: `instance_id` and `public_ip`. The public IP only exists if the subnet assigns public IPs, like the public subnets in Project 3.

## 5. How I tested it and what happened

I can't deploy, so I'm limited to `validate` and `plan`:

1. `terraform init` downloads the provider.
2. `terraform fmt` tidies the formatting.
3. `terraform validate` checks the configuration.
4. `terraform plan` runs with fake credentials set as environment variables and the provider's skip settings, with the AMI lookup turned off and a documentation address for SSH:

   `terraform plan -var="use_ami_lookup=false" -var="ssh_ip=203.0.113.10/32"`

**Results:** Add the actual validation result and the resource summary from Terraform plan . Also mention the main settings checked, such as the SSH source, HTTP rule, encrypted disk and termination protection.

![aws-ec2-infrastructure](screenshots/plan-01.png)
![aws-ec2-infrastructure](screenshots/plan-02.png)
![aws-ec2-infrastructure](screenshots/plan-03.png)
![aws-ec2-infrastructure](screenshots/plan-04.png)
![aws-ec2-infrastructure](screenshots/plan-05.png)
![aws-ec2-infrastructure](screenshots/plan-06.png)
![aws-ec2-infrastructure](screenshots/plan-07.png)

Things that went wrong while writing it:

- I left a registry template placeholder as the default for `instance_type`.
- I put the true/false AMI switch where the AMI ID belonged.
- My HTTP rule was written as an egress rule, with the wrong source and pointing at the VPC instead of the security group.
- I set the SSH rule's `to_port` to a CIDR block instead of a port number.
- I used `security_groups` instead of `vpc_security_group_ids` on the instance.

## 6. What I would improve next time

- Deploy it to a real account, then try the SSH and HTTP rules for real.
- Replace SSH with AWS Systems Manager Session Manager, so no inbound port is needed.
- Require IMDSv2 on the instance, to harden the metadata service.
- Put a load balancer in front of the server instead of exposing the instance directly.
- Use HTTPS (port 443) with a certificate instead of plain HTTP.
- Add an IAM instance profile with minimum permissions, and CloudWatch monitoring (which is what Project 5 does).
- Reference the VPC and subnet from my Project 3 outputs instead of pasting IDs.

## How to use it

1. Install Terraform. An internet connection is needed for the first `terraform init`.
2. Provide AWS credentials as environment variables, never in the code.
3. Run:

   ```bash
   terraform init
   terraform fmt
   terraform validate
   terraform plan -var="ssh_ip=<your-ip>/32"
   ```

4. Only run `terraform apply` with a real account and real VPC and subnet IDs.
5. To delete the server, first turn off termination protection, then run `terraform destroy`.
