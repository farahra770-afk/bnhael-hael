import { describe, expect, it } from "vitest";
import { assemblyLineError, assemblyRequirements, isSellable, isSemiFinished, isProductionTarget } from "./production";

describe("production paths", () => {
  it("excludes semi-finished pieces from sales", () => {
    expect([{ kind: "semi", active: true }, { kind: "finished", active: true }].filter(isSellable)).toEqual([{ kind: "finished", active: true }]);
  });
  it("keeps a separate semi-finished inventory", () => {
    expect([{ kind: "semi" }, { kind: "finished" }].filter(isSemiFinished)).toEqual([{ kind: "semi" }]);
  });
  it("requires two wardrobe sides per assembled wardrobe from the selected branch", () => {
    const rows = assemblyRequirements([{ component_id: "side", qty: 2 }], 3, [{ product_id: "side", branch_id: "carpentry", stock: 10 }, { product_id: "side", branch_id: "other", stock: 100 }], "carpentry");
    expect(rows[0]).toMatchObject({ required: 6, available: 10 });
  });
  it("supports direct manufacturing of either full products or semi-finished pieces", () => {
    expect(isProductionTarget({ kind: "finished", active: true }, "direct")).toBe(true);
    expect(isProductionTarget({ kind: "semi", active: true }, "direct")).toBe(true);
    expect(isProductionTarget({ kind: "semi", active: true }, "assembly")).toBe(false);
  });
  it("rejects zero piece quantities", () => {
    expect(assemblyLineError([{ component_id: "side", qty: "0" }])).not.toBeNull();
  });
  it("rejects duplicate assembly pieces", () => {
    expect(assemblyLineError([{ component_id: "side", qty: "2" }, { component_id: "side", qty: "1" }])).not.toBeNull();
  });
});