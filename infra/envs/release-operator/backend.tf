terraform {
  # Backends can't use variables; the bucket must equal infra/bootstrap state_bucket_name.
  # Own state key: routine envs/prod release plans never touch or replace the release-operator EC2,
  # and an operator stack apply can never mutate production services.
  backend "s3" {
    bucket       = "shrincs-review-tofu-state-097610387654"
    key          = "release-operator/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    kms_key_id   = "alias/shrincs-review-tofu-state"
    use_lockfile = true
  }
}
