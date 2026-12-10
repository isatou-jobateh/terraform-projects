# AWS Monitoring and Alerting (Terraform)

A Terraform configuration that watches the CPU usage of an EC2 instance, shows it on a CloudWatch dashboard, and sends an email alert when the instance is too busy. 

## 1. What I wanted to build

After working with networking and EC2, I wanted to learn how to monitor a server and know when something needs attention.

I decided to use CloudWatch to monitor CPU usage, create an alarm when CPU usage stays high, and use SNS to send an email notification. I also wanted to learn how dashboards, alarms and notifications work together in AWS, and how to create them using Terraform.

## 2. Why I wanted to learn this

I wanted to learn how to keep track of what is happening on a cloud server after it has been created. I was interested in understanding how CloudWatch monitors resources, how alarms detect high CPU usage, and how SNS can send notifications.

This project helped me practise how monitoring and alerts work together and how to create them using Terraform.

## 3. What I researched and the alternatives I considered

- **Checking the console by hand.** It doesn't scale, and nobody is watching at 3am.
- **Setting the alarm up in the console.** Quick, but it isn't recorded or repeatable.
- **Third-party monitoring tools.** Powerful, but they add cost and accounts. CloudWatch is built into AWS and needs nothing extra.
- **Notifying through other channels** such as Slack or PagerDuty. SNS can feed those later. Email was the requirement, and it's the simplest to start with.
- **Alarming on a single spike.** A one-off burst isn't a real problem, so the alarm waits for sustained high CPU.

I read the Terraform Registry pages for `aws_sns_topic`, `aws_sns_topic_subscription`, `aws_cloudwatch_metric_alarm` and `aws_cloudwatch_dashboard`.

## 4. Why I chose this solution

### How it works

1. The EC2 instance reports its `CPUUtilization` to CloudWatch automatically.
2. A CloudWatch **alarm** checks the average CPU every 5 minutes.
3. If the average is above 80% for **2 checks in a row** (about 10 minutes), the alarm goes into the ALARM state, assuming both evaluation periods must breach the threshold.
4. The alarm sends a message to an **SNS topic**.
5. The topic delivers it to an **email subscription**.
6. A CloudWatch **dashboard** shows the same CPU metric as a graph.

### What it builds

| Resource | Purpose |
|----------|---------|
| `aws_sns_topic` | The channel that alerts are published to |
| `aws_sns_topic_subscription` | Sends the topic's messages to an email address |
| `aws_cloudwatch_metric_alarm` | Watches CPU and fires above 80% for a sustained period |
| `aws_cloudwatch_dashboard` | A graph of the instance's CPU |

The references connect them. The subscription uses the topic's ARN, and the alarm lists the topic's ARN as its action, so Terraform builds the topic first without needing `depends_on`.

### Design choices

- **Sustained, not instant.** A 5-minute period with 2 evaluation periods means a brief spike doesn't wake anyone up. The trade-off is that a real problem takes about 10 minutes to be reported.
- **The threshold is a variable** (default 80), so it can be tuned without editing the alarm.
- **The instance is chosen by a variable.** The alarm and dashboard are tied to one instance through its ID, so the same code can monitor any server.
- **The dashboard is built with `jsonencode()`.** It turns Terraform values into the JSON that CloudWatch expects, so I'm not hand-writing JSON that could break.
- **Tags** on the resources that support them record the project, environment and that Terraform manages them.

### Security notes

- **Email addresses are private details.** My real address is only in `terraform.tfvars`, which is in `.gitignore`. The code and screenshots use a placeholder.
- **No credentials in the code.** They're only ever environment variables.
- **The instance ID is a placeholder.** It's a clearly labelled example, not a real server.
- **Email subscriptions need confirmation.** After a real deployment, AWS sends a confirmation email. The subscription remains pending until the recipient confirms it, and notifications won't be delivered to that email address until confirmation.
- **SNS topic access needs reviewing.** I used the default access policy. Before using the topic in production, I would review the policy and restrict publishing and subscription permissions to the required accounts and services.

### Variables and outputs

| Variable | Default | Purpose |
|----------|---------|---------|
| `aws_region` | `eu-west-1` | Region used by the provider and dashboard |
| `instance_id` | example value | The EC2 instance to monitor (not a real instance) |
| `alert_email_address` | `alert@example.com` | Where alerts are sent |
| `cpu_threshold` | `80` | CPU percentage that triggers the alarm |
| `project_name` | `aws-infrastructure-project` | Used in names and tags |
| `environment` | `dev` | Used in names and tags |

Outputs: `alarm_name`, `sns_topic_arn` and `dashboard_name`.

## 5. How I tested it and what happened

1. `terraform init` downloaded the AWS provider.
2. `terraform fmt` tidied the formatting.
3. `terraform validate` returned `Success! The configuration is valid.`
4. `terraform plan` ran with fake credentials set as environment variables and the provider's skip settings, using a placeholder email address.


The plan showed **4 to add, 0 to change, 0 to destroy**, with the alarm and dashboard named from my project and environment, and the topic ARN as known after apply.

![aws-infrastructure-project](screenshots/plan-01.png)
![aws-infrastructure-project](screenshots/plan-02.png)
![aws-infrastructure-project](screenshots/plan-03.png)
![aws-infrastructure-project](screenshots/plan-04.png)
![aws-infrastructure-project](screenshots/plan-05.png)
![aws-infrastructure-project](screenshots/plan-06.png)

Things that went wrong along the way:

- I created the subscription but forgot the SNS topic itself, and pointed the subscription at itself.
- The alarm's action used the subscription's ARN instead of the topic's.
- I used `GreaterThanOrEq`, which isn't a valid comparison operator.
- My outputs returned whole resources instead of the one value I wanted.
- I made the CPU threshold a string instead of a number.
- `terraform init` stalled on the big AWS provider download again, so I reused a copy from an earlier project.

## 6. What I would improve next time

- Deploy it to a real account, confirm the subscription, and push CPU up to see the alarm actually fire.
- Add an OK action, so I'm told when the problem clears, and set how missing data is treated, so a stopped instance doesn't hide silently.
- Monitor more than CPU: memory and disk need the CloudWatch agent, and I'd add status check alarms.
- Reference the instance ID from my EC2 project's output, instead of pasting a placeholder.
- Encrypt the SNS topic and tighten its access policy.
- Send alerts to a team channel such as Slack as well as email.
- Add more dashboard widgets, such as network traffic.

## How to use it

1. Install Terraform. An internet connection is needed for the first `terraform init`.
2. Set your own values in `terraform.tfvars` (a real instance ID and email address). Don't commit this file.
3. Provide AWS credentials as environment variables, never in the code.
4. Run `terraform init`, `terraform fmt`, `terraform validate` and `terraform plan`.
5. Only run `terraform apply` with a real account. Afterwards, confirm the subscription from the email AWS sends.

## Cost and security notes

- CloudWatch alarms, dashboards and SNS can have charges when deployed, so check pricing first.
- Never commit `terraform.tfvars`, `*.tfstate` or credentials.
