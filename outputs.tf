output "website_url" {
  description = "Public URL of the S3 static website (HTTP only)."
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}

output "bucket_name" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.site.id
}