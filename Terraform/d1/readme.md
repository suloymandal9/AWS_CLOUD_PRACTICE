# Terraform Project: AWS S3 Static Website Hosting

## Project Overview

This project demonstrates how to provision and configure an Amazon S3 bucket using **Terraform (Infrastructure as Code)** and host a static website on AWS S3.

All infrastructure configurations are managed through Terraform instead of manually configuring resources in the AWS Management Console.

## Tech Stack

- AWS S3
- Terraform
- HCL (HashiCorp Configuration Language)
- HTML

## Project Architecture

```text
Terraform Configuration
        |
        v
    AWS Provider
        |
        v
    S3 Bucket
        |
        |---- Ownership Controls
        |
        |---- Public Access Configuration
        |
        |---- Bucket ACL
        |
        |---- Upload index.html
        |
        |---- Upload error.html
        |
        v
 Static Website Hosting
        |
        v
   Website Endpoint
        |
        v
   Public Website
```

## Step-by-Step Implementation

### Step 1: Configure AWS Provider

Configured the AWS provider in Terraform using the AWS provider plugin.

- Specified the AWS provider source.
- Configured the AWS provider version.
- Selected the AWS region: `ap-southeast-2` (Sydney).

### Step 2: Create S3 Bucket

Created an Amazon S3 bucket using the `aws_s3_bucket` Terraform resource.

- Used a Terraform variable to define the bucket name.
- Provisioned the S3 bucket through Terraform.

### Step 3: Configure Bucket Ownership Controls

Used `aws_s3_bucket_ownership_controls` to configure object ownership.

Configured:

```hcl
object_ownership = "BucketOwnerPreferred"
```

This configuration establishes the bucket owner's preferred ownership of uploaded objects.

### Step 4: Configure Public Access Block

Used `aws_s3_bucket_public_access_block` to configure the four public access settings.

Configured all four settings as `false` to allow the public ACL configuration used in this project.

### Step 5: Configure Bucket ACL

Used `aws_s3_bucket_acl` to configure public-read access.

```hcl
acl = "public-read"
```

Added dependencies on bucket ownership controls and public access block configuration.

### Step 6: Upload Website Files

Used the `aws_s3_object` Terraform resource to upload website files into the S3 bucket.

Uploaded:

- `index.html` – Main website page.
- `error.html` – Custom error page.

Configured the content type as `text/html` and public-read ACL for both objects.

### Step 7: Enable Static Website Hosting

Used `aws_s3_bucket_website_configuration` to enable static website hosting.

Configured:

- Index document: `index.html`
- Error document: `error.html`

Added a dependency on the bucket ACL configuration.

### Step 8: Verify Website

After applying the Terraform configuration:

1. Opened the AWS Management Console.
2. Navigated to Amazon S3.
3. Selected the created bucket.
4. Opened the Properties section.
5. Located Static Website Hosting.
6. Accessed the website using the S3 website endpoint.
7. Verified that the uploaded HTML website was accessible.

## Terraform Commands Used

| Command | Purpose |
|---|---|
| `terraform init` | Initialize Terraform and download providers |
| `terraform validate` | Validate Terraform configuration |
| `terraform plan` | Preview infrastructure changes |
| `terraform apply -auto-approve` | Provision AWS resources |
| `terraform destroy` | Remove Terraform-managed infrastructure |

## Key Learnings

Through this project, I gained practical experience with:

- Infrastructure as Code using Terraform.
- AWS provider configuration.
- Creating AWS S3 buckets using Terraform.
- Terraform variables and resource references.
- S3 bucket ownership controls.
- S3 public access block configuration.
- Bucket ACL and object permissions.
- Uploading files to S3 using Terraform.
- Configuring S3 static website hosting.
- Deploying and verifying a static website using an S3 website endpoint.

## Project Outcome

Successfully provisioned an AWS S3 bucket and configured static website hosting using Terraform.

The website files were uploaded through Terraform, and the hosted website was verified using the S3 website endpoint.

## Security Note

This project uses public-read ACLs and disables S3 public access block protections for demonstration purposes.

For production deployments, consider keeping ACLs disabled, using a controlled bucket policy, and hosting through Amazon CloudFront with a private S3 origin.

## Conclusion

This project helped me understand how Terraform automates AWS infrastructure provisioning and how Amazon S3 can be used to host static websites without managing EC2 instances or servers.
