# Runbook: Dedicated Release-Operator EC2 (`infra/envs/release-operator`)

A dedicated, **agent-free** ARM64 Graviton3 EC2 host for running production releases (`bun run release:prepare`, `release:preflight`, `release:deploy`, and `tofu apply` on `infra/envs/prod`).

## Why a Separate Stack & Host
- **Hard isolation from coding agents:** No coding agents (Antigravity, Claude Code, OpenCode) are installed on this host. Once migrated, strip production SSM, S3 artifact write, and OpenTofu state permissions from your coding-agent box's IAM role so agents physically cannot mutate production.
- **Separate OpenTofu state (`release-operator/terraform.tfstate`):** Routine `envs/prod` release plans never touch, modify, or replace the operator EC2 you are deploying from.
- **Zero standing production permissions:** The EC2 instance profile attaches **only** a minimal inline Session Manager agent policy (`ssm:UpdateInstanceInformation`, `ssm:DescribeInstanceProperties`, and `ssmmessages:{Create,Open}{Control,Data}Channel` — no `AmazonSSMManagedInstanceCore`, no Parameter Store reads, no Run Command, no S3/Lambda/EC2 writes). Every privileged production action still requires your interactive **AWS SSO + MFA** session.
- **Zero inbound ports & no SSH:** Security group has zero ingress rules, no EC2 key pair, and `sshd` is masked in cloud-init. Access is strictly outbound-initiated **AWS SSM Session Manager**.
- **Native ARM64 builds & idle auto-stop:** `m7g.2xlarge` (8 vCPU, 32 GiB RAM, 100 GiB encrypted gp3 EBS) builds the ARM64 `shrincs-api` binary natively in Docker with zero QEMU overhead, and automatically powers off after 2 hours of complete inactivity (~$10/month idle EBS cost).

---

## 1. One-Time Provisioning (Owner MFA Session)

From your current admin workstation / AWS SSO MFA session (with OpenTofu `1.13.11`):

```bash
cd infra/envs/release-operator
tofu init
tofu plan -out=/tmp/release-op.plan
```

Review the plan (creates an isolated `/24` VPC, zero-ingress security group, minimal Session Manager-only role, and one encrypted `m7g.2xlarge` ARM64 EC2), then apply:

```bash
tofu apply /tmp/release-op.plan
rm -f /tmp/release-op.plan
tofu output
```

Record the printed **`instance_id`** (e.g. `i-0123456789abcdef0`).

Wait ~3–4 minutes for cloud-init to finish installing Docker, OpenTofu `1.13.11`, Bun `1.4.5`, AWS CLI v2, and `gh`.

---

## 2. Connect & First-Time Operator Setup

Connect via AWS SSM Session Manager (after `aws sso login --profile <your-sso-profile>`):

```bash
aws ssm start-session --target <instance_id> --region us-east-1
```

Switch to the `ubuntu` login shell and verify cloud-init finished cleanly:

```bash
sudo su - ubuntu
cloud-init status --wait
bun --version        # expect 1.4.5
tofu version         # expect v1.13.11
docker --version
aws --version
gh --version
systemctl is-active ssh.service 2>&1 || true  # expect inactive / masked
```

Set up your private operator files on the new host (`umask 077`):

1. **Clone the trusted repository:**
   ```bash
   umask 077
   git clone https://github.com/shrincsnet/shrincs.review.git ~/shrincs-release-git
   ```
2. **Configure AWS SSO (`~/.aws/config`, mode `0600` — config only, never static access keys):**
   Copy your existing SSO profile block (`sso_start_url`, `sso_region`, `sso_account_id`, `sso_role_name`, `region = us-east-1`) into `~/.aws/config` and `chmod 600 ~/.aws/config`.
3. **Copy your authoritative private `launch.tfvars` and `shrincs-release.env` (`chmod 600`):**
   - Transfer `~/launch.tfvars.current` to `~/launch.tfvars.current` (`chmod 600`) on the new host.
   - Copy `shrincs-deploy` (if you use the wrapper) to `~/shrincs-deploy` (`chmod 700`).
   - Update `ADMIN_INSTANCE="<new_instance_id>"` in `~/.config/shrincs-release.env` (`chmod 600`).
4. **Authenticate `gh` read-only** (if desired for CI run lookups): `gh auth login`.

---

## 3. Lock Down the Coding-Agent Box (Important!)

Once you have completed your first successful deploy from the new Release Operator EC2:

1. Remove `ssm:SendCommand`, `s3:PutObject` (artifacts/state buckets), and any OpenTofu/prod-write policies from the **coding-agent EC2's** IAM role.
2. Delete `~/launch.tfvars*`, `~/shrincs-release-git`, and `~/shrincs-rel2-*` from the coding-agent box so only the dedicated Release Operator EC2 holds authoritative production release state.

---

## 4. Day-to-Day Release Workflow

```bash
# 1. Start the operator EC2 (if auto-stopped) and wait until SSM is online (~30s)
aws ec2 start-instances --instance-ids <instance_id> --region us-east-1

# 2. Open an interactive SSM Session Manager shell
aws ssm start-session --target <instance_id> --region us-east-1
sudo su - ubuntu

# 3. Run the pinned release flow (MFA + plan review + typed approval)
~/shrincs-deploy deploy <merged_main_sha> --build-rust
```

When you exit the session and no release/build is running, `shrincs-idle-autostop.timer` powers the box off automatically after `120` minutes (or run `aws ec2 stop-instances --instance-ids <instance_id> --region us-east-1` immediately).
