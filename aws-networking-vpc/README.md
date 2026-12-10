# AWS Networking with Terraform

A Terraform configuration for a custom AWS network: one VPC with two Availability Zones, each holding a public and a private subnet. 

## 1. What I wanted to build

I wanted to learn how networking works in AWS and how different parts of a network connect. I decided to build a VPC with public and private subnets across two Availability Zones.

I wanted to understand how internet gateways and route tables work, and what makes a subnet public or private. I also wanted to practise creating these resources with Terraform instead of setting everything up manually in the AWS console.


## 2.## 2. Why I wanted to learn this

I wanted to understand how different parts of an AWS network work together. I was especially interested in learning the difference between public and private subnets, how route tables control traffic, and how an internet gateway connects a VPC to the internet.

This project gave me a chance to practise these concepts and see how they can be set up using Terraform.

## 3. What I researched and the alternatives I considered

- **The default VPC.** AWS gives every account one, but I can't control its design, and it isn't a good model for a company that wants separation.
- **Building it in the AWS console.** Quick, but not repeatable or reviewable.
- **A ready-made VPC module.** It would be faster, but I wouldn't learn how the pieces connect. I built each resource myself.
- **One subnet per type instead of two AZs.** Simpler, but if that zone has an outage, everything goes down. Using two zones is the standard starting point for resilience.
- **A NAT Gateway for the private subnets.** It would let private resources reach the internet outbound, I left it out on purpose (see below).

I read the Terraform Registry pages for `aws_vpc`, `aws_subnet`, `aws_internet_gateway`, `aws_route_table` and `aws_route_table_association`.

## 4. Why I chose this solution

### Architecture

![AWS networking architecture](screenshots/aws-networking-vpc-diagram.png)

| Resource | Count | Purpose |
|----------|-------|---------|
| `aws_vpc` | 1 | The isolated network, `10.0.0.0/16`, with DNS support and hostnames on |
| `aws_subnet` (public) | 2 | `10.0.1.0/24` and `10.0.2.0/24`, one per Availability Zone |
| `aws_subnet` (private) | 2 | `10.0.11.0/24` and `10.0.12.0/24`, one per Availability Zone |
| `aws_internet_gateway` | 1 | The door between the VPC and the internet |
| `aws_route_table` | 2 | One public, one private |
| `aws_route_table_association` | 4 | Links each subnet to its route table |

The subnets use `count` over a list of CIDRs, so each type is written once. Each copy picks its CIDR and Availability Zone with `count.index`.

### Public versus private subnets

A subnet isn't public because of its name. It's public because its route table has a route to the internet gateway.

- **Public subnets** are linked to a route table with a default route, `0.0.0.0/0`, pointing at the internet gateway. They also assign public IPs on launch.
- **Private subnets** are linked to a route table with no internet route to the internet gateway. They can communicate with other resources in the VPC through the local route, but they don't have direct internet access. Additional security controls, such as security groups and network ACLs, are still needed to control traffic between resources.

### Routing

Both public subnets share one route table, and both private subnets share another. Sharing means a change to a route is made in one place. The route tables are what the subnets depend on, so Terraform builds the VPC, then the subnets and gateway, then the route tables and associations.

### Security choices

- **Private subnets have no internet route.** They don't have direct internet access through an internet gateway.
- **No public IPs on private subnets.** Only the public subnets assign them.
- **No NAT Gateway.** It would give the private subnets an outbound path I haven't needed yet. If a private resource ever needs general outbound internet access, a NAT Gateway would be the next step. VPC endpoints are another option for privately accessing supported AWS services.
- **No EC2 instances.** This project is only the network. Adding servers would need security decisions (security groups, key pairs) that belong to a later project.
- **Two Availability Zones** provide a foundation for resilience. If one zone experiences an outage, resources in the other zone can remain available, provided the application is designed to use both zones.
- **Common tags** (project, environment, managed by) on every resource, with a `Name` tag on each, so resources are easy to find, own and track on a bill.
- **Secrets stay out of Git.** `terraform.tfvars`, state files and `.terraform/` are in `.gitignore`, and credentials are only ever environment variables.

### Variables and outputs

| Variable | Default | Purpose |
|----------|---------|---------|
| `vpc_cidr` | `10.0.0.0/16` | Address range of the VPC |
| `public_subnet_cidrs` | `10.0.1.0/24`, `10.0.2.0/24` | Public subnets, one per zone |
| `private_subnet_cidrs` | `10.0.11.0/24`, `10.0.12.0/24` | Private subnets, one per zone |
| `availability_zones` | `eu-west-1a`, `eu-west-1b` | Zones used, matched to subnets by position |
| `project_name` | `aws networking vpc` | Used in tags and names |
| `environment` | `dev` | Used in tags |

Outputs: `vpc_id`, `public_subnet_ids` and `private_subnet_ids`.

I passed the Availability Zones in as a variable instead of looking them up from AWS, because the lookup needs a live connection and my plan runs without an account.

## 5. How I tested it and what happened

I couldn't deploy, so I validated and planned only:

1. `terraform init` downloaded the AWS provider.
2. `terraform fmt` tidied the formatting.
3. `terraform validate` returned `Success! The configuration is valid.`
4. `terraform plan` ran with fake credentials set as environment variables, plus the provider's skip settings, so it never contacted AWS.

The plan showed **12 to add, 0 to change, 0 to destroy**, with the right CIDRs, tags and Availability Zones, and the outputs listed as known after apply.

![aws-networking-vpc](screenshots/plan-01.png)
![aws-networking-vpc](screenshots/plan-02.png)
![aws-networking-vpc](screenshots/plan-03.png)
![aws-networking-vpc](screenshots/plan-04.png)
![aws-networking-vpc](screenshots/plan-05.png)
![aws-networking-vpc](screenshots/plan-06.png)
![aws-networking-vpc](screenshots/plan-07.png)
![aws-networking-vpc](screenshots/plan-08.png)


Things that went wrong along the way:

- My first subnet list held names like "public-subnet" instead of CIDR blocks.
- I used a resource type that doesn't exist (`aws_networkin_vpc`).
- I put lists in my tags, but tags only accept text.
- I forgot `count` on the subnets and associations, and used `map_customer_owned_ip_on_launch` where I needed `map_public_ip_on_launch`.
- I wrote a route as `route = {` instead of a `route {` block.
- `terraform init` failed with `bad record MAC` on a weak connection, so I reused the provider already downloaded for my S3 project.
- `plan` failed until I set fake credentials again in the new terminal.

## 6. What I would improve next time

- Deploy it to a real account and check the route tables in the console.
- Look up the Availability Zones from AWS instead of hardcoding them, and add validation for the CIDR variables.
- Add a NAT Gateway for the private subnets once outbound access is genuinely needed.
- Add security groups and network ACLs, and VPC flow logs for visibility.
- Use `for_each` with a map for the subnets, so each has a clear name instead of a numeric index.
- Put the network in a reusable module, so future projects can call it.

## How to use it

1. Install Terraform. An internet connection is needed for the first `terraform init`.
2. Optionally copy `terraform.tfvars.example` to `terraform.tfvars` and change the values.
3. Provide AWS credentials as environment variables, never in the code.
4. Run `terraform init`, `terraform fmt`, `terraform validate` and `terraform plan`.
5. Only run `terraform apply` with a real account, after reading the plan.

