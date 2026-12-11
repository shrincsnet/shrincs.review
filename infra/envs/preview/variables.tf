# Preview root (ADR 5097). No secret values.

variable "account_id" {
  type    = string
  default = "097610387654"
}

variable "region" {
  description = "Everything here is us-east-1 (CloudFront certificates must be in us-east-1)."
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  type    = string
  default = "shrincs-review"
}

variable "zone_id" {
  description = "Existing public hosted zone for shrincs.review. Only new names are added (allow_overwrite = false)."
  type        = string
  default     = "Z05318173R0IA1CU2LA1P"
}

variable "preview_domain" {
  description = "Parent of the per-branch names: <slug>.<preview_domain>."
  type        = string
  default     = "preview.shrincs.review"
}

variable "github_repository" {
  description = "owner/name allowed to assume the deployer role, from refs/heads/preview/* only."
  type        = string
  default     = "shrincsnet/shrincs.review"
}

# This repository uses GitHub's immutable OIDC subject (GET /repos/{repo}/actions/oidc/customization/sub:
# use_immutable_subject = true), so tokens carry `repo:<owner>@<owner_id>/<name>@<repo_id>:ref:...`, not
# `repo:<owner>/<name>:ref:...`. The numeric IDs survive renames and cannot be claimed by a recreated repository.
variable "github_oidc_subject_repo" {
  description = "The repo part of the OIDC sub claim as GitHub emits it for github_repository (immutable form)."
  type        = string
  default     = "shrincsnet@366761564/shrincs.review@1490990366"
}

variable "object_expiry_days" {
  description = "Preview objects are deleted this many days after upload; a branch pushed again is re-uploaded."
  type        = number
  default     = 30
}

variable "max_ttl_seconds" {
  description = "CloudFront TTL ceiling for previews (at most 60 s)."
  type        = number
  default     = 60
  validation {
    condition     = var.max_ttl_seconds >= 0 && var.max_ttl_seconds <= 60
    error_message = "max_ttl_seconds must be between 0 and 60."
  }
}

variable "hsts_max_age_seconds" {
  description = "Same value as modules/web-host hsts_max_age_seconds (short max-age, no preload; 03 §2.3 G)."
  type        = number
  default     = 86400
}

variable "price_class" {
  type    = string
  default = "PriceClass_100"
}
