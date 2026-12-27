import { existsSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { INFRA, read, resources, stripComments } from "./hcl.ts";

const DIR = join(INFRA, "envs/release-operator");

describe("dedicated release-operator EC2 stack (infra/envs/release-operator)", () => {
  const main = stripComments(read(join(DIR, "main.tf")));
  const backend = stripComments(read(join(DIR, "backend.tf")));
  const versions = stripComments(read(join(DIR, "versions.tf")));
  const vars = stripComments(read(join(DIR, "variables.tf")));
  const cloudInit = read(join(DIR, "cloud-init.yaml.tftpl"));

  it("uses its own S3 state key separate from envs/prod with encryption and native locking", () => {
    expect(backend).toMatch(/backend\s+"s3"/);
    expect(backend).toMatch(/key\s*=\s*"release-operator\/terraform\.tfstate"/);
    expect(backend).toMatch(/encrypt\s*=\s*true/);
    expect(backend).toMatch(/use_lockfile\s*=\s*true/);
    expect(backend).toMatch(/kms_key_id\s*=\s*"alias\/shrincs-review-tofu-state"/);
  });

  it("pins OpenTofu and the AWS provider exactly matching envs/prod and commits .terraform.lock.hcl", () => {
    expect(versions).toMatch(/required_version\s*=\s*">= 1\.13\.0, < 1\.14\.0"/);
    expect(versions).toMatch(/version\s*=\s*"= 6\.75\.0"/);
    expect(versions).not.toMatch(/~>/);
    expect(existsSync(join(DIR, ".terraform.lock.hcl"))).toBe(true);
  });

  it("enforces zero inbound rules, no SSH key pair, sshd disabled, IMDSv2 hop limit 1, and encrypted EBS", () => {
    expect(resources(main, "aws_vpc_security_group_ingress_rule")).toHaveLength(0);
    expect(main).not.toMatch(/\bingress\s*\{/);

    const inst = resources(main, "aws_instance").find((r) => r.name === "operator");
    expect(inst).toBeDefined();
    expect(inst?.body).not.toMatch(/key_name/);
    expect(inst?.body).toMatch(/http_tokens\s*=\s*"required"/);
    expect(inst?.body).toMatch(/http_put_response_hop_limit\s*=\s*1\b/);
    expect(inst?.body).toMatch(/encrypted\s*=\s*true/);
    expect(inst?.body).toMatch(/volume_type\s*=\s*"gp3"/);
    expect(inst?.body).toMatch(/ignore_changes\s*=\s*\[\s*ami\s*\]/);

    expect(cloudInit).toContain("systemctl mask ssh.service ssh.socket");
  });

  it("grants only least-privilege Session Manager agent rights (no AmazonSSMManagedInstanceCore, no Parameter Store, zero prod deploy permissions)", () => {
    expect(resources(main, "aws_iam_role_policy_attachment")).toHaveLength(0);
    expect(resources(main, "aws_iam_policy")).toHaveLength(0);
    expect(resources(main, "aws_iam_role_policy")).toHaveLength(1);
    expect(main).not.toMatch(/AmazonSSMManagedInstanceCore|ssm:GetParameter|ec2messages:|AdministratorAccess|ssm:SendCommand|s3:PutObject|lambda:UpdateFunctionCode/);
    const doc = /data "aws_iam_policy_document" "ssm_agent" \{([\s\S]*?)\n\}/.exec(main)?.[1] ?? "";
    expect(doc).toContain("ssm:UpdateInstanceInformation");
    expect(doc).toContain("ssmmessages:CreateControlChannel");
    expect(doc).toContain("ssmmessages:OpenDataChannel");
  });

  it("defaults to ARM64 Graviton (m7g.2xlarge) and pins Bun 1.4.5 and OpenTofu 1.13.11", () => {
    expect(vars).toMatch(/variable\s+"instance_type"[\s\S]*?default\s*=\s*"m7g\.2xlarge"/);
    expect(vars).toMatch(/variable\s+"bun_version"[\s\S]*?default\s*=\s*"1\.4\.5"/);
    expect(vars).toMatch(/variable\s+"tofu_version"[\s\S]*?default\s*=\s*"1\.13\.11"/);
    expect(cloudInit).toContain("sha256sum -c -");
  });

  it("ships an operator runbook", () => {
    expect(existsSync(join(INFRA, "docs/runbooks/release-operator.md"))).toBe(true);
  });
});
