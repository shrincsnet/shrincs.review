output "preview_role_arn" {
  description = "Set as the repository variable PREVIEW_ROLE_ARN (docs/runbooks/preview.md)."
  value       = aws_iam_role.deployer.arn
}

output "preview_bucket" {
  value = aws_s3_bucket.preview.bucket
}

output "distribution_id" {
  value = aws_cloudfront_distribution.preview.id
}

output "distribution_domain" {
  value = aws_cloudfront_distribution.preview.domain_name
}

output "github_oidc_provider_arn" {
  description = "The account's single GitHub OIDC provider; other roots read it with a data source."
  value       = aws_iam_openid_connect_provider.github.arn
}
