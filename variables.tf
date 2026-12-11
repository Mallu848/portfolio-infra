variable "aws_region" {
  description = "AWS region for the bucket."
  type        = string
  default     = "us-east-2"
}

variable "aws_profile" {
  description = "Named AWS CLI profile Terraform should use."
  type        = string
  default     = "terraform-portfolio"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for the site."
  type        = string
}

variable "site_dir" {
  description = "Folder containing the website files to upload."
  type        = string
  default     = "site"
}