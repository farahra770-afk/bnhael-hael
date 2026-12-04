import { describe, expect, it } from "vitest";
import { productStateLabel, transferDestinations, transferQtyError } from "./inventory-ops";

describe("inventory operations", () => {
  it("never offers the source branch as a transfer destination", () => {
    expect(transferDestinations("workshop", [
      { id: "workshop", name: "الورشة", kind: "workshop" },
      { id: "showroom", name: "المعرض", kind: "showroom" },
    ]).map((b) => b.id)).toEqual(["showroom"]);
  });
  it("rejects a quick transfer above the available quantity", () => {
    expect(transferQtyError(3, 2, "showroom")).toBe("الكمية أكبر من المتاح (2)");
  });
  it("accepts a positive quantity within available stock", () => {
    expect(transferQtyError(2, 2, "showroom")).toBeNull();
  });
  it("distinguishes ready-to-paint base products from colored finished products", () => {
    expect(productStateLabel({ kind: "finished", base_product_id: null })).toBe("منتج أساسي — جاهز للدهان");
    expect(productStateLabel({ kind: "finished", base_product_id: "base" })).toBe("منتج تام ملوّن");
  });
});
