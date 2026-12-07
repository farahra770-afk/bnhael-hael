import { describe, expect, it } from "vitest";
import { effectiveDelete, effectiveRead, effectiveSeePage, effectiveWrite, type Grant } from "./permissions";

const g = (module: Grant["module"], r: boolean, w: boolean, d: boolean): Grant => ({ module, can_read: r, can_write: w, can_delete: d });

describe("per-employee permission overrides", () => {
  it("admin can open a section outside the role, view only", () => {
    const grants = [g("purchases", true, false, false)];
    expect(effectiveRead(["sales"], grants, "purchases")).toBe(true);
    expect(effectiveWrite(["sales"], grants, "purchases")).toBe(false);
    expect(effectiveSeePage(["sales"], grants, "/purchases/invoices")).toBe(true);
  });
  it("admin can hide a section the role allows", () => {
    const grants = [g("sales", false, false, false)];
    expect(effectiveRead(["sales"], grants, "sales")).toBe(false);
    expect(effectiveSeePage(["sales"], grants, "/sales/invoices")).toBe(false);
  });
  it("delete only where granted and editable", () => {
    expect(effectiveDelete(["sales"], [], "sales")).toBe(false);
    expect(effectiveDelete(["sales"], [g("sales", true, true, true)], "sales")).toBe(true);
    expect(effectiveDelete(["sales"], [g("sales", true, false, true)], "sales")).toBe(false);
    expect(effectiveDelete(["sales"], [g("sales", true, true, true)], "finance")).toBe(false);
  });
  it("overrides never limit the administrator", () => {
    expect(effectiveWrite(["admin"], [g("sales", false, false, false)], "sales")).toBe(true);
  });
});
