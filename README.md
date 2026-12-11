# Portfolio Website on AWS, Built with Terraform

My portfolio website, hosted on AWS and defined entirely in Terraform. One command builds the whole thing: a private S3 bucket, a CloudFront distribution that serves it over HTTPS, and every page uploaded from the `site` folder.

**Live site:** https://YOUR-DISTRIBUTION.cloudfront.net

## Architecture

```
Visitor --HTTPS--> CloudFront --Origin Access Control--> Private S3 bucket
```

- The S3 bucket is **private**. All four public access block settings are on.
- A bucket policy lets only **my CloudFront distribution** read objects, using an `AWS:SourceArn` condition.
- CloudFront provides HTTPS with its free default certificate, redirects HTTP to HTTPS, and turns the private bucket's 403 on a missing page into a friendly 404 page.

## What Terraform manages

| Resource | Purpose |
|----------|---------|
| `aws_s3_bucket` | Holds the site files |
| `aws_s3_bucket_public_access_block` | Keeps the bucket private |
| `aws_s3_bucket_policy` | Allows read access only from the CloudFront distribution |
| `aws_s3_object` (one per file) | Uploads every file in `site/` with the right content type |
| `aws_cloudfront_origin_access_control` | Lets CloudFront sign requests to S3 |
| `aws_cloudfront_distribution` | Serves the site over HTTPS |

## Key decisions

- **Least-privilege IAM user instead of root.** Terraform runs as a dedicated user whose policy is scoped to this bucket and the CloudFront actions it needs.
- **Named AWS CLI profile.** No access keys appear in code, config files or the repo.
- **`for_each` with `fileset`.** Every file in `site/` uploads automatically, including subfolders. Adding a page needs no Terraform changes.
- **`etag` with `filemd5`.** Editing a page changes its fingerprint, so Terraform re-uploads only that file.
- **Private bucket with Origin Access Control** instead of public S3 website hosting. A public bucket is a common source of data leaks.
- **`moved` block** when switching the bucket policy from public to CloudFront. It renames the resource in state instead of destroying and recreating it.
- **Pinned provider version with the lock file committed**, so every run uses the same AWS provider.
- **State and variable values stay out of Git.** `terraform.tfstate` and `terraform.tfvars` are in `.gitignore`.

## Repository layout

```
portfolio-infra/
├── versions.tf          # Terraform and provider version pins
├── variables.tf         # Input variables (bucket name, site folder)
├── main.tf              # Bucket, access block, policy, file uploads
├── cloudfront.tf        # CloudFront distribution and access control
├── outputs.tf           # Site URL and bucket name
├── terraform.tfvars     # Your bucket name (not committed)
├── .terraform.lock.hcl  # Provider lock file (committed)
└── site/
    ├── index.html
    ├── style.css
    ├── error.html
    └── assets/
        └── resume.pdf
```

## How to deploy

Prerequisites: Terraform, the AWS CLI, and an AWS CLI profile for an IAM user with the project's permissions.

1. Create `terraform.tfvars` with a globally unique bucket name:

   ```hcl
   bucket_name = "your-unique-bucket-name"
   ```

2. Run the standard workflow:

   ```powershell
   terraform init
   terraform fmt
   terraform validate
   terraform plan
   terraform apply
   ```

3. CloudFront takes 5 to 15 minutes to deploy. When it finishes, Terraform prints the site URL:

   ```powershell
   terraform output website_url
   ```

To update the site, edit files in `site/`, then run `terraform plan` and `terraform apply`. The plan shows only the files that changed.

## Verify it's private

The page loads through CloudFront, but the S3 address directly returns 403:

```powershell
Invoke-WebRequest -Uri "https://<your-bucket>.s3.us-east-2.amazonaws.com/index.html" -SkipHttpErrorCheck | Select-Object StatusCode
```

Expected status: `403`.

## Drift detection

I deleted a file from the bucket in the AWS console, ran `terraform plan`, and Terraform detected the missing object and planned to restore it. Running `terraform apply` put it back. That is infrastructure drift being caught and repaired from code.

## Cost

S3 storage and CloudFront at demo traffic cost pennies per month. I set an AWS budget alert so a mistake can't turn into a surprise bill.

## What I would add next

- Remote state in S3 with locking, so a team can share it safely
- A custom domain with Route 53 and an ACM certificate
- A GitHub Actions workflow that runs `terraform fmt -check`, `validate` and `plan` on every pull request

## What I learned

- Writing Terraform with providers, variables, resources, outputs, locals and data sources
- Reading a plan critically before every apply
- Securing a static site with CloudFront and Origin Access Control instead of a public bucket
- Refactoring safely with a `moved` block
- Managing credentials with a least-privilege IAM user and a named profile