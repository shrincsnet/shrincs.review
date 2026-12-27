# No secret values here. Operator SSO config, launch.tfvars, and release receipts stay private on the host.

variable "account_id" {
  type        = string
  default     = "097610387654"
  description = "AWS account ID where the dedicated release-operator EC2 runs."
}

variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region (must match envs/prod)."
}

variable "name_prefix" {
  type        = string
  default     = "shrincs-release-op"
  description = "Resource name prefix for the isolated release-operator stack."
}

variable "vpc_cidr" {
  type        = string
  default     = "10.99.0.0/24"
  description = "Isolated VPC CIDR for the release-operator host (separate from envs/prod)."
}

variable "subnet_cidr" {
  type        = string
  default     = "10.99.0.0/25"
  description = "Single subnet CIDR inside the isolated release-operator VPC."
}

variable "availability_zone" {
  type        = string
  default     = ""
  description = "Optional AZ (e.g. us-east-1a); leave blank to let AWS choose."
}

variable "instance_type" {
  type        = string
  default     = "m7g.2xlarge"
  description = "ARM64 Graviton instance type for native ARM64 rust-api Docker builds and OpenTofu deploys (default: m7g.2xlarge, 8 vCPU / 32 GiB RAM)."
  validation {
    condition     = can(regex("^(m7g|c7g|m8g|c8g|r7g|r8g)\\.", var.instance_type))
    error_message = "instance_type must be an ARM64 Graviton family (m7g/c7g/m8g/c8g/r7g/r8g) so rust-api builds natively without QEMU emulation."
  }
}

variable "root_volume_gb" {
  type        = number
  default     = 100
  description = "Encrypted gp3 root EBS volume size in GiB (holds Docker cache, git worktrees, release artifacts, and receipts)."
  validation {
    condition     = var.root_volume_gb >= 60 && var.root_volume_gb <= 1000
    error_message = "root_volume_gb must be between 60 and 1000 GiB."
  }
}

variable "ubuntu_ami_id" {
  type        = string
  default     = ""
  description = "Optional pinned Ubuntu 24.04 LTS arm64 AMI ID; leave blank to look up the latest Canonical arm64 server image."
}

variable "bun_version" {
  type        = string
  default     = "1.4.5"
  description = "Pinned Bun version installed for the ubuntu operator user (must match CI and release scripts)."
}

variable "tofu_version" {
  type        = string
  default     = "1.13.11"
  description = "Pinned OpenTofu version installed on the operator host (must match infra/envs/prod/versions.tf)."
}

variable "enable_idle_autostop" {
  type        = bool
  default     = true
  description = "When true, cleanly powers off the instance after idle_autostop_minutes with zero active sessions or release/build processes."
}

variable "idle_autostop_minutes" {
  type        = number
  default     = 120
  description = "Minutes of complete operator inactivity before auto-stopping the EC2 instance when enable_idle_autostop = true."
  validation {
    condition     = var.idle_autostop_minutes >= 30 && var.idle_autostop_minutes <= 1440
    error_message = "idle_autostop_minutes must be between 30 and 1440 minutes."
  }
}
