terraform {
  # Backends can't use variables; the bucket must equal infra/bootstrap state_bucket_name. Own state key: a preview
  # apply can never plan a change to the website (envs/prod) or mail (envs/mail), and neither of them touches
  # previews (ADR 5097).
  backend "s3" {
    bucket       = "shrincs-review-tofu-state-097610387654" # UNVERIFIED: must equal bootstrap state_bucket_name
    key          = "preview/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
