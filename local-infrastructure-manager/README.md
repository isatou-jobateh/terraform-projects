# Local Infrastructure Manager (Terraform)

A small Terraform project that creates and manages project files on my own computer. It was my first project, built to learn how Terraform works before touching the cloud.

## 1. The problem I wanted to solve

Every project needs the same basic files, like an info file and a welcome message. Writing them by hand each time is boring, and when something changes (the owner, the environment) I have to remember to update every file.

I wanted to describe what I need once, in code, and let Terraform create and update the files for me.

## 2. Who has this problem and why it matters

Anyone who sets up the same thing over and over: developers starting projects, and teams running dev, staging and prod environments. Doing it by hand leads to typos and files that don't match each other.

The same problem is much bigger in cloud work, where the "files" are servers and databases. I'm working towards a cloud engineering role, so I wanted to learn the workflow on something small and safe.

## 3. What I researched and the alternatives I considered

- **Making the files by hand.** Simple, but it's the repetition I wanted to get rid of.
- **A shell or Python script.** It would work, but a script lists steps. I would have to write the checks for what already exists myself.
- **Terraform.** I describe the result I want, and it works out what to create, change or delete. It also remembers what it made.

I used the `local` provider because it creates files on my own machine.

## 4. Why I chose this solution

I picked Terraform because `init`, `plan` and `apply` are part of the same workflow used for managing real cloud infrastructure, and `plan` shows me what will happen before it happens.

### What it builds

- `project_info.txt`: always created. Its content is built in a `locals` block using `upper()` and `format()`.
- `project_summary.txt`: only created when the `create_file` switch is `true`. This uses `count` with a conditional.
- `Welcome_message.txt`: created by a child module called `project-message`.

### How the two modules work together

The **root module** (`main.tf`, `variables.tf`, `outputs.tf`) is the manager. It takes the settings, tidies them up, creates the main files and prints the results.

The **child module** (`modules/project-message`) has one job: the welcome message. The root passes it the owner and environment, it builds "Welcome Aisha, to the dev environment.", saves it to a file and sends the message back as an output. Keeping it separate means I can reuse it in another project with different values.

### Variables and outputs

| Variable | Default | What it does |
|----------|---------|--------------|
| `project_name` | `local infrastructure manager` | Shown in the info file (made uppercase) |
| `project_owner` | `Aisha` | Used in the files and welcome message |
| `environment` | `dev` | Environment label |
| `create_file` | `false` | Turns the summary file on or off |

Outputs: `welcome_message`, `main_project_filename`, `project_name`, `summary_file_status`, and `project_summary_file`. When the switch is off, `count` becomes 0, so there is no summary file to reference. I used `one()` to handle the empty list and return `null` instead of causing an error.

### Security choices

This project only touches my laptop, so the risks are small, but I still built in some good habits:

- **No cloud, no credentials.** Nothing leaves my machine, and there are no keys or passwords anywhere.
- **Private values stay out of Git.** `terraform.tfvars`, the state files (`*.tfstate`, `*.tfstate.*`) and the `.terraform/` folder are in `.gitignore`. State files can hold sensitive data, so they should never be pushed.
- **A template for other people.** `terraform.tfvars.example` shows the format without my real values.
- **Pinned provider.** The `terraform` block names the `local` provider and its version, so a future update can't quietly change how it behaves.
- **Plan before apply.** I read every plan before applying it.
- **One thing I noticed:** the planned file permission was `0777`, which allows read, write and execute permissions for everyone. Although this was acceptable for experimenting, I would use more restrictive permissions for files containing important information.

## 5. How I tested it and what happened

- **Plan with the defaults:** one file to create, and the outputs I expected.
- **Apply and check:** `project_info.txt` and `Welcome_message.txt` appeared with the right content.
- **Switch on:** `terraform apply -var="create_file=true"` created `project_summary.txt`, and the status changed to "Enabled".
- **Switch off:** applying again with `create_file=false` deleted the summary file, so `count` works both ways.
- **Changing a value:** I set `environment = "staging"` in `terraform.tfvars`. The plan showed the files being replaced with the new text, which proved my values file was being read. I hadn't expected Terraform to replace files rather than edit them.

Mistakes along the way that taught me something:
- I wrote `local-file` instead of `local_file`. Resource types use underscores.
- I put `upper()` in a variable default, which isn't allowed. Functions go in `locals`.
- My `format()` call had placeholders but no values to fill them.
- `terraform init` failed with no internet, because it has to download the provider the first time.
- The summary output broke when `count` was 0, until I used `one()`.

## 6. What I would improve next time

- Set safer file permissions instead of the default.
- Validate the `environment` variable so only dev, staging or prod is accepted.
- Pin the provider version more carefully and run `terraform validate` before every commit.
- Keep names consistent from the start, with no typos.
- Move on to real cloud resources, which is what I did in project 2.

## How to run it

1. Install Terraform. You need internet for the first `terraform init` only.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and change the values.
3. Run `terraform init`, `terraform plan`, then `terraform apply`.
4. For the summary file: `terraform apply -var="create_file=true"`.
5. To remove everything it made: `terraform destroy`.