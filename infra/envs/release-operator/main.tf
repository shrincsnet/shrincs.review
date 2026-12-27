# Dedicated, agent-free Release Operator EC2 (separate OpenTofu root & S3 state from envs/prod).
#
# Security posture:
# - Isolated VPC with ZERO inbound security group rules, no SSH key pair, and sshd disabled in cloud-init.
# - Accessed exclusively via AWS SSM Session Manager (owner SSO + MFA).
# - Minimal inline EC2 instance profile (Session Manager channels + ssm:UpdateInstanceInformation ONLY;
#   no AmazonSSMManagedInstanceCore, no Parameter Store reads, no Run Command, ZERO standing prod deploy
#   permissions). Every prod plan/apply, S3 release upload, and prod SSM install requires the owner's
#   interactive AWS SSO MFA session inside shrincs-deploy / release:deploy.
# - Native ARM64 Graviton3 (m7g.2xlarge) for fast native ARM64 rust-api Docker packaging.
# - Encrypted gp3 EBS root volume, IMDSv2 required (hop limit 1), optional idle auto-stop.

data "aws_ami" "ubuntu" {
  count       = var.ubuntu_ami_id == "" ? 1 : 0
  owners      = ["099720109477"] # Canonical
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }
  filter {
    name   = "architecture"
    values = ["arm64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  ubuntu_ami = var.ubuntu_ami_id != "" ? var.ubuntu_ami_id : data.aws_ami.ubuntu[0].id
}

# ---------------------------------------------------------------- isolated VPC (no coupling to envs/prod)

resource "aws_vpc" "operator" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "${var.name_prefix}-vpc" }
}

resource "aws_internet_gateway" "operator" {
  vpc_id = aws_vpc.operator.id
  tags   = { Name = "${var.name_prefix}-igw" }
}

resource "aws_subnet" "operator" {
  vpc_id                  = aws_vpc.operator.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.availability_zone != "" ? var.availability_zone : null
  map_public_ip_on_launch = true
  tags                    = { Name = "${var.name_prefix}-subnet" }
}

resource "aws_route_table" "operator" {
  vpc_id = aws_vpc.operator.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.operator.id
  }
  tags = { Name = "${var.name_prefix}-rt" }
}

resource "aws_route_table_association" "operator" {
  subnet_id      = aws_subnet.operator.id
  route_table_id = aws_route_table.operator.id
}

# Zero inbound rules: all operator access is outbound-initiated AWS SSM Session Manager.
resource "aws_security_group" "operator" {
  name        = "${var.name_prefix}-sg"
  description = "Dedicated release-operator EC2: zero inbound access, outbound HTTPS/HTTP/DNS/NTP only."
  vpc_id      = aws_vpc.operator.id
  tags        = { Name = "${var.name_prefix}-sg" }
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.operator.id
  description       = "Outbound HTTPS for SSM Session Manager, AWS APIs, GitHub, Docker Hub, and OpenTofu registries."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "http" {
  security_group_id = aws_security_group.operator.id
  description       = "Outbound HTTP for Ubuntu APT security mirrors."
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "dns_udp" {
  security_group_id = aws_security_group.operator.id
  description       = "Outbound DNS (UDP) to VPC resolver."
  ip_protocol       = "udp"
  from_port         = 53
  to_port           = 53
  cidr_ipv4         = var.vpc_cidr
}

resource "aws_vpc_security_group_egress_rule" "dns_tcp" {
  security_group_id = aws_security_group.operator.id
  description       = "Outbound DNS (TCP) to VPC resolver."
  ip_protocol       = "tcp"
  from_port         = 53
  to_port           = 53
  cidr_ipv4         = var.vpc_cidr
}

resource "aws_vpc_security_group_egress_rule" "ntp" {
  security_group_id = aws_security_group.operator.id
  description       = "Outbound NTP (UDP) for clock sync."
  ip_protocol       = "udp"
  from_port         = 123
  to_port           = 123
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------------------------------------------------------------- minimal instance role (SSM Session Manager ONLY)

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Intentionally grants ZERO production deploy permissions (no S3, no Lambda, no EC2, no Parameter Store,
# no ssm:SendCommand / ec2messages). All privileged release actions use the owner's interactive AWS SSO + MFA
# credentials at deploy time.
resource "aws_iam_role" "operator" {
  name               = "${var.name_prefix}-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
  tags               = { "shrincs:role" = "release-operator" }
}

# Least-privilege Session Manager agent rights only (never AmazonSSMManagedInstanceCore, which also grants
# ssm:GetParameter* and other broad reads).
data "aws_iam_policy_document" "ssm_agent" {
  statement {
    sid = "SsmAgentCore"
    actions = [
      "ssm:UpdateInstanceInformation",
      "ssm:DescribeInstanceProperties",
    ]
    resources = ["*"]
  }
  statement {
    sid = "SessionManagerChannels"
    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ssm" {
  name   = "ssm-session-manager"
  role   = aws_iam_role.operator.id
  policy = data.aws_iam_policy_document.ssm_agent.json
}

resource "aws_iam_instance_profile" "operator" {
  name = "${var.name_prefix}-profile"
  role = aws_iam_role.operator.name
}

# ---------------------------------------------------------------- release-operator EC2 instance

resource "aws_instance" "operator" {
  ami                         = local.ubuntu_ami
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.operator.id
  vpc_security_group_ids      = [aws_security_group.operator.id]
  iam_instance_profile        = aws_iam_instance_profile.operator.name
  associate_public_ip_address = true
  ebs_optimized               = true
  # No key pair: SSM Session Manager only.

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_gb
    encrypted             = true
    delete_on_termination = true
  }

  user_data_replace_on_change = false
  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    bun_version           = var.bun_version
    tofu_version          = var.tofu_version
    enable_idle_autostop  = var.enable_idle_autostop
    idle_autostop_minutes = var.idle_autostop_minutes
  })

  # Preserve operator state (launch.tfvars, release receipts, git mirror) across Ubuntu AMI updates.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name           = var.name_prefix
    "shrincs:role" = "release-operator"
  }
}
