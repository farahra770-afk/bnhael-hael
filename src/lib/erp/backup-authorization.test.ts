import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { describe, expect, it } from "vitest";

// Opt-in live checks using a real temporary session; never log its credentials.
const live = process.env.ERP_DATABASE_AUTH_TESTS === "1";
function query(sql: string): Record<string, unknown>[] {
  return JSON.parse(execFileSync("lovable", ["supabase", "query", sql, "--json"], {
    encoding: "utf8", stdio: ["ignore", "pipe", "pipe"],
  })).rows;
}

function client() {
  const env = readFileSync(".env", "utf8");
  const value = (name: string) => env.match(new RegExp(`^${name}=["']?([^"'\\n]+)`, "m"))?.[1];
  const url = value("VITE_SUPABASE_URL");
  const key = value("VITE_SUPABASE_PUBLISHABLE_KEY");
  if (!url || !key) throw new Error("Missing public client configuration");
  return { url, key };
}

describe.runIf(live)("business backup authorization", () => {
  it("denies anonymous execution", () => {
    expect(query("SELECT has_function_privilege('anon', 'public.download_business_backup()', 'EXECUTE') AS allowed"))
      .toEqual([{ allowed: false }]);
  });

  it("rejects actual anonymous backup requests", async () => {
    const { url, key } = client();
    const response = await fetch(`${url}/rest/v1/rpc/download_business_backup`, {
      method: "POST", headers: { apikey: key, "Content-Type": "application/json" }, body: "{}",
    });
    expect([401, 403]).toContain(response.status);
    expect((await response.json()).code).toBe("42501");
  });

  it("enforces the real caller's role and preserves the 50-table backup for authorized managers", async () => {
    const { url, key } = client();
    const minted = JSON.parse(readFileSync(`${homedir()}/.cache/lovable-auth/session.json`, "utf8"));
    const response = await fetch(`${url}/rest/v1/rpc/download_business_backup`, {
      method: "POST", headers: { apikey: key, Authorization: `Bearer ${minted.session.access_token}`, "Content-Type": "application/json" }, body: "{}",
    });
    const data = await response.json();
    if (process.env.ERP_BACKUP_EXPECT_DENIED === "1") {
      expect(response.status).toBe(403);
      expect(data.code).toBe("42501");
      expect(data.message).toBe("النسخ الاحتياطية متاحة لمدير النظام والمدير العام فقط");
      expect(data.tables).toBeUndefined();
      return;
    }
    expect(response.status).toBe(200);
    expect(data.format).toBe("erp-business-backup");
    expect(Object.keys(data.tables)).toHaveLength(50);
    expect(data.includes_auth_credentials).toBe(false);
    expect(data.includes_image_files).toBe(false);
    expect(Array.isArray(data.tables.sales_invoices)).toBe(true);
    expect(Array.isArray(data.tables.service_order_materials)).toBe(true);
  });
});