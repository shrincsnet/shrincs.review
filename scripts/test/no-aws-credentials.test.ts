// vitest.config.ts removes the AWS credentials of the machine running the tests.
import { execFileSync } from "node:child_process";
import { devNull } from "node:os";
import { STSClient } from "@aws-sdk/client-sts";
import { describe, expect, it } from "vitest";

const REMOVED = ["AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN", "AWS_PROFILE", "AWS_ROLE_ARN", "AWS_WEB_IDENTITY_TOKEN_FILE"];
const SET = { AWS_EC2_METADATA_DISABLED: "true", AWS_CONFIG_FILE: devNull, AWS_SHARED_CREDENTIALS_FILE: devNull };

describe("AWS credentials in tests", () => {
  it("are absent from the worker environment", () => {
    for (const name of REMOVED) expect(process.env[name], name).toBeUndefined();
    expect({ ...process.env }).toMatchObject(SET);
  });

  it("are absent from child processes", () => {
    const out = execFileSync(process.execPath, ["-e", "console.log(JSON.stringify(process.env))"], { encoding: "utf8" });
    const env = JSON.parse(out) as Record<string, string>;
    for (const name of REMOVED) expect(env[name], name).toBeUndefined();
    expect(env).toMatchObject(SET);
  });

  it("cannot be resolved by an unmocked SDK client", async () => {
    const client = new STSClient({ region: "us-east-1" });
    await expect(client.config.credentials()).rejects.toThrow(/credentials/i);
    client.destroy();
  });
});
