# AWS Secure Storage (Terraform)

A Terraform configuration for a private, encrypted, versioned Amazon S3 bucket. 

## 1. The problem I wanted to solve

Imagine a company needs a place to keep project documents and backups. The storage has to be private, encrypted, and protected against files being overwritten or deleted by mistake. Setting that up by clicking through the AWS console is easy to get wrong, and one missed setting can leave a bucket public.

I wanted every setting written in code, so the same secure bucket is created the same way every time.

## 2. Who has this problem and why it matters

Any team storing files in the cloud. Misconfigured S3 buckets are one of the most common causes of data leaks, usually because a bucket was left public or unencrypted. And without version history, an overwritten file is gone for good.

I'm aiming for a cloud engineering role, so I wanted to practise building storage the secure way from the start.

## 3. What I researched and the alternatives I considered

- **The AWS console.** Quick, but nothing is recorded and I can't review or repeat it.
- **Putting everything inside the bucket resource.** Older tutorials do this. In the current AWS provider, versioning, encryption and public access are separate resources, so I used those.
- **KMS encryption.** It gives more control, but it needs an extra key resource and costs money. I chose AES256 instead.
- **Skipping the public access block** because buckets are private by default. I decided against it, because a later policy or ACL change could expose the bucket without anyone noticing.

I read the Terraform Registry pages for each resource to learn the required arguments.

## 4. Why I chose this solution

### Infrastructure

| Resource | Purpose |
|----------|---------|
| `aws_s3_bucket` | The bucket, named from a variable and tagged |
| `aws_s3_bucket_versioning` | Keeps previous versions of every object |
| `aws_s3_bucket_server_side_encryption_configuration` | Encrypts stored data |
| `aws_s3_bucket_public_access_block` | Blocks public access through bucket ACLs and public bucket policies |

Each security resource points at the bucket with `aws_s3_bucket.aws_bucket.id`. That reference also tells Terraform to build the bucket first, so I didn't need `depends_on`.

### Security choices

- **Versioning is on.** If someone overwrites or deletes a file by mistake, an earlier version can be recovered.
- **Encryption uses AES256.** S3 encrypts every object at rest with keys it manages. It's free and needs no extra resources. Using a customer-managed KMS key would provide more control over key policies, rotation and auditing, although it would introduce additional costs and configuration.
- **All four public access settings are `true`.** Each closes a different door: new public ACLs, existing public ACLs, public bucket policies, and public access through any policy.
- **Tags come from a `locals` block.** They identify the project, environment and Terraform ownership, making it easier to organize resources, track ownership and support cost allocation.
- **No default for the bucket name.** S3 names are unique across all of AWS, so I set mine in `terraform.tfvars`.
- **Secrets stay out of Git.** `terraform.tfvars`, the state files and `.terraform/` are in `.gitignore`, and credentials are only ever provided as environment variables.

### Variables and outputs

| Variable | Default | Purpose |
|----------|---------|---------|
| `bucket_name` | none, required | Unique bucket name (lowercase letters, numbers, hyphens) |
| `project_name` | `aws secure storage` | Used in tags |
| `environment` | `dev` | Used in tags |

Outputs: `bucket_name`, `bucket_arn`, `bucket_id` and `resource_info` (the tags).

## 5. How I tested it and what happened

I couldn't deploy, so I tested without touching AWS:

1. `terraform init` downloaded the AWS provider.
2. `terraform fmt` tidied the formatting.
3. `terraform validate` returned `Success! The configuration is valid.`
4. `terraform plan` ran with placeholder credentials set as environment variables, plus the provider's skip settings (`skip_credentials_validation`, `skip_requesting_account_id`, `skip_metadata_api_check`). This allowed me to review the planned resources without using valid AWS account credentials or deploying anything.

The plan showed **4 to add, 0 to change, 0 to destroy**. I checked for the bucket name from my variable with all its tags, versioning `Enabled`, `AES256` encryption, all four public access settings `true`, and the ARN and ID as `(known after apply)`. 

# Plan screenshots

![aws-secure-storage](screenshots/plan-01.png)
![aws-secure-storage](screenshots/plan-02.png)
![aws-secure-storage](screenshots/plan-03.png)
![aws-secure-storage](screenshots/plan-04.png)

I did **not** run `terraform apply`, validated it and reviewed the plan, but I did not deploy it, because I don't have a working AWS account.

Things that went wrong:
- `terraform init` kept timing out and once failed with `bad record MAC`. The AWS provider is a big download and my connection was unstable, so I retried.
- I used a resource type that doesn't exist (`aws_s3_bucket_encryption`). The real one is `aws_s3_bucket_server_side_encryption_configuration`.
- I wrote the tags as one long string, but they need to be key-value pairs.
- I missed  a resource name, which `validate` caught.
- `plan` first failed with "No valid credential sources found", because the provider tries to log in before planning.

## 6. What I would improve next time

- Deploy to a real AWS account and check the settings in the console.
- Validate `bucket_name` so a bad name fails early with a clear message.
- Use shorter tag keys without spaces, like `Project` and `Environment`.
- Add a bucket policy that denies non-HTTPS requests, plus access logging.
- Consider KMS encryption and MFA delete for more sensitive data.


## How to use it

1. Install Terraform. You need internet for the first `terraform init`.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and set a unique `bucket_name`.
3. Run `terraform init`, `terraform fmt`, `terraform validate`, `terraform plan`.
4. Only run `terraform apply` with a real account, after reading the plan.

