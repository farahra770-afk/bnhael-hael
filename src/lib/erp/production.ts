import { toNum } from "./format";
import type { Row } from "./db";

export const PRODUCTION_PATHS = [
  { value: "direct", label: "تصنيع مباشر من المواد الأولية" },
  { value: "assembly", label: "تجميع من قطع نصف مصنعة" },
];

export const isFinished = (product: Row) => product.kind === "finished";
export const isSemiFinished = (product: Row) => product.kind === "semi";
export const isSellable = (product: Row) => isFinished(product) && product.active !== false;
export const isProductionTarget = (product: Row, path: string) => product.active !== false && (path !== "assembly" || isFinished(product));

export function assemblyRequirements(lines: Row[], count: unknown, stock: Row[], branch: string): (Row & { component_id: string; required: number; available: number })[] {
  return lines.map((l) => ({
    ...l,
    component_id: String(l.component_id),
    required: toNum(l.qty) * toNum(count),
    available: toNum(stock.find((s) => s.product_id === l.component_id && (s.branch_id ?? "") === branch)?.stock),
  }));
}

export function assemblyLineError(lines: { component_id: string; qty: string }[]): string | null {
  if (lines.some((l) => !l.component_id || toNum(l.qty) <= 0)) return "كل قطعة تحتاج اسماً وكمية أكبر من صفر";
  if (new Set(lines.map((l) => l.component_id)).size !== lines.length) return "القطعة مكررة في مكونات التجميع";
  return null;
}