// Product classification: category (type, e.g. «دولاب ملابس») → wood → model → shape → color.
export type AttrKey = "wood" | "model" | "shape" | "color";

export const PRODUCT_ATTRS: { key: AttrKey; label: string; hint: string }[] = [
  { key: "wood", label: "نوع الخشب", hint: "مثال: ماليزي، سويدي" },
  { key: "model", label: "الصنف / الموديل", hint: "مثال: 6 أبواب، 4 أبواب" },
  { key: "shape", label: "الشكل", hint: "مثال: شكل 1، كلاسيك" },
  { key: "color", label: "اللون", hint: "مثال: أبيض، بني" },
];

export type ProductAttrs = Partial<Record<AttrKey, string | null>>;

/** «دولاب ملابس - ماليزي - 6 أبواب - شكل 2 - أبيض» — empty parts are skipped. */
export function buildProductName(category: string | null | undefined, attrs: ProductAttrs): string {
  return [category, attrs.wood, attrs.model, attrs.shape, attrs.color]
    .map((x) => String(x ?? "").trim())
    .filter(Boolean)
    .join(" - ");
}

export type RankDim = "product" | "category" | AttrKey;
export const RANK_DIMS: { value: RankDim; label: string }[] = [
  { value: "product", label: "المنتج" },
  { value: "category", label: "النوع (التصنيف)" },
  { value: "wood", label: "نوع الخشب" },
  { value: "model", label: "الصنف / الموديل" },
  { value: "shape", label: "الشكل" },
  { value: "color", label: "اللون" },
];

type SaleLine = { product_id: string; product_name?: string | null; qty: unknown; line_total: unknown; invoice_id?: string };
type ProductInfo = { id: string; name?: string | null; category_id?: string | null } & ProductAttrs;

const n = (v: unknown) => (Number.isFinite(Number(v)) ? Number(v) : 0);

/** Groups sold lines by one classification level; best sellers (by quantity) first. */
export function rankSales(
  lines: SaleLine[],
  products: Map<string, ProductInfo>,
  categories: Map<string, string>,
  dim: RankDim,
): { id: string; label: string; qty: number; total: number; invoices: number }[] {
  const out = new Map<string, { id: string; label: string; qty: number; total: number; inv: Set<string> }>();
  for (const l of lines) {
    const p = products.get(l.product_id);
    let key: string;
    let label: string;
    if (dim === "product") {
      key = l.product_id;
      label = p?.name ?? l.product_name ?? "—";
    } else if (dim === "category") {
      key = p?.category_id ?? "";
      label = (key && categories.get(key)) || "بدون تصنيف";
    } else {
      const v = String(p?.[dim] ?? "").trim();
      key = v;
      label = v || "غير محدد";
    }
    const g = out.get(key) ?? { id: key || "-", label, qty: 0, total: 0, inv: new Set<string>() };
    g.qty += n(l.qty);
    g.total += n(l.line_total);
    if (l.invoice_id) g.inv.add(l.invoice_id);
    out.set(key, g);
  }
  return [...out.values()]
    .map((g) => ({ id: g.id, label: g.label, qty: g.qty, total: g.total, invoices: g.inv.size }))
    .sort((a, b) => b.qty - a.qty || b.total - a.total);
}
