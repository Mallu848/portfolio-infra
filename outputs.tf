output "website_url" {
  description = "HTTPS URL served by CloudFront."
  value       = "https://${aws_cloudfront_distribution.site.domain_name}"
}

output "bucket_name" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.site.id
}