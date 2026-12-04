import { toNum } from "./format";
import type { Row } from "./db";

export type TransferTarget = { id: string; name: string; kind?: string };

/** The quick transfer always has one explicit destination; never transfer to the same branch. */
export function transferDestinations(sourceBranchId: string, branches: TransferTarget[]): TransferTarget[] {
  return branches.filter((b) => b.id !== sourceBranchId && b.kind !== "other");
}

/** Validate the quantity before saving; the database independently rechecks branch stock. */
export function transferQtyError(quantity: unknown, available: unknown, destinationId: string): string | null {
  const q = toNum(quantity);
  if (!destinationId) return "اختر المخزن المحوّل إليه";
  if (q <= 0) return "أدخل كمية أكبر من صفر";
  if (q > toNum(available) + 0.0005) return `الكمية أكبر من المتاح (${+toNum(available).toFixed(3)})`;
  return null;
}

export function productStateLabel(product: Row): string {
  if (product.kind === "semi") return "قطعة نصف مصنعة";
  return product.base_product_id ? "منتج تام ملوّن" : "منتج أساسي — جاهز للدهان";
}
