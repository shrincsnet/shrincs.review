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
