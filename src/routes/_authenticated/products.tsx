import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { ProductCostingEditor } from "@/components/erp/ProductCosting";
import { CrudPage } from "@/components/erp/CrudPage";
import { StatCard, StatGrid, RefFilter, NativeSelect } from "@/components/erp/kit";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { toast } from "sonner";
import { db, errorMessage, useLookup, useRows, type Row } from "@/lib/erp/db";
import { activeField, branchField } from "@/lib/erp/fields";
import { PRODUCT_KINDS } from "@/lib/erp/labels";
import { money, qty, sum, toNum } from "@/lib/erp/format";
import { useMe } from "@/hooks/use-me";
import { ItemThumb, useImageUrls } from "@/components/erp/ItemImage";
import { PRODUCT_ATTRS, type AttrKey } from "@/lib/erp/catalog";

export const Route = createFileRoute("/_authenticated/products")({
  head: () => ({
    meta: [
      { title: "المنتجات ومكوناتها — المحاسب الذكي" },
      { name: "description", content: "المنتجات ومكوناتها ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:title", content: "المنتجات ومكوناتها — المحاسب الذكي" },
      { property: "og:description", content: "المنتجات ومكوناتها ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Products,
});

function Products() {
  const cats = useLookup("product_categories");
  const costs = useRows("v_product_costs", { order: "code" }).data ?? [];
  const stock = useRows("v_product_stock", { order: "code" }).data ?? [];
  const costMap = new Map(costs.map((c) => [c.id, c]));
  const stockMap = new Map(stock.map((s) => [s.id, s]));
  const [bomFor, setBomFor] = useState<Row | null>(null);
  const [cat, setCat] = useState("");
  const [kind, setKind] = useState("");
  const [attr, setAttr] = useState<Record<AttrKey, string>>({ wood: "", model: "", shape: "", color: "" });
  const optionRows = useRows("product_options", { order: "name", ascending: true }).data ?? [];
  const { can } = useMe();
  const photos = useRows("products", { select: "id,image_url", order: "code" }).data ?? [];
  const urls = useImageUrls(photos.map((p) => p.image_url));

  return (
    <>
      <CrudPage
        title="المنتجات ومكوناتها"
        subtitle="سجّل المنتج وقائمة المواد المكوّنة له وأجوره في نموذج واحد، وتُحسب التكلفة والربح تلقائياً"
        table="products"
        module="production"
        newLabel="منتج جديد"
        onNew={() => setBomFor({})}
        onEdit={async (row) => {
          const { data, error } = await db.from("products").select("*").eq("id", row.id).maybeSingle();
          if (error || !data) return toast.error(error ? errorMessage(error) : "المنتج غير موجود");
          setBomFor(data as Row);
        }}
        order="code"
        ascending
        branchFilter
        searchKeys={["code", "name", "size", "wood", "model", "shape", "color"]}
        filterRows={(rows) =>
          rows.filter(
            (r) =>
              (!cat || r.category_id === cat) &&
              (!kind || r.kind === kind) &&
              PRODUCT_ATTRS.every((a) => !attr[a.key] || String(r[a.key] ?? "").trim() === attr[a.key]),
          )
        }
        toolbarExtra={
          <>
            <RefFilter table="product_categories" value={cat} onChange={setCat} allLabel="كل التصنيفات" />
            {PRODUCT_ATTRS.map((a) => (
              <NativeSelect
                key={a.key}
                className="w-auto min-w-[130px]"
                aria-label={a.label}
                value={attr[a.key]}
                onChange={(v) => setAttr((x) => ({ ...x, [a.key]: v }))}
                placeholder={`${a.label}: الكل`}
                options={optionRows.filter((o) => o.kind === a.key).map((o) => ({ value: o.name, label: o.name }))}
              />
            ))}
            <NativeSelect aria-label="نوع المنتج" value={kind} onChange={setKind} options={PRODUCT_KINDS} placeholder="كل أنواع المنتجات" />
          </>
        }
        stats={(rows) => (
          <StatGrid cols={3}>
            <StatCard label="عدد المنتجات" value={rows.length} />
            <StatCard label="متوسط تكلفة الوحدة" tone="gold" value={money(rows.length ? sum(rows, (r) => costMap.get(r.id)?.unit_cost) / rows.length : 0)} />
            <StatCard label="المخزون (قطع)" value={qty(sum(rows, (r) => stockMap.get(r.id)?.stock))} />
          </StatGrid>
        )}
        fields={[
          { name: "name", label: "اسم المنتج", required: true },
          { name: "kind", label: "نوع المنتج", type: "select", options: PRODUCT_KINDS, required: true, default: "finished" },
          { name: "category_id", label: "التصنيف", type: "ref", ref: "product_categories" },
          { name: "size", label: "المقاس" },
          { name: "unit", label: "وحدة الإنتاج", type: "select", options: [{ value: "قطعة", label: "قطعة" }, { value: "طقم", label: "طقم" }], required: true, default: "قطعة" },
          { ...branchField(), label: "الفرع الأساسي" },
          { name: "sale_price", label: "سعر البيع", type: "number", min: 0, default: 0 },
          { name: "labor_cost", label: "تكلفة العمالة للوحدة", type: "number", min: 0, default: 0 },
          { name: "overhead_cost", label: "مصروف صناعي للوحدة", type: "number", min: 0, default: 0 },
          { name: "other_cost", label: "تكلفة أخرى للوحدة", type: "number", min: 0, default: 0 },
          { name: "notes", label: "ملاحظات", type: "textarea" },
          activeField,
        ]}
        columns={[
          {
          key: "name",
          label: "المنتج",
          primary: true,
          render: (r) => (
            <span className="flex items-center gap-2">
              <ItemThumb url={urls.get(r.image_url ?? "")} alt={r.name} className="size-8" />
              {r.name}
            </span>
          ),
          csv: (r) => r.name,
        },
          { key: "code", label: "الكود" },
          { key: "kind", label: "النوع", render: (r) => r.kind === "semi" ? "نصف مصنع" : "تام الصنع" },
          { key: "category_id", label: "التصنيف", ref: cats, hideOnMobile: true },
          ...PRODUCT_ATTRS.map((a) => ({ key: a.key, label: a.label, hideOnMobile: true, render: (r: Row) => r[a.key] || "—", csv: (r: Row) => r[a.key] ?? "" })),
          { key: "unit_cost", label: "تكلفة الوحدة", type: "money", render: (r) => <span className="num">{money(costMap.get(r.id)?.unit_cost)}</span>, csv: (r) => toNum(costMap.get(r.id)?.unit_cost) },
          { key: "sale_price", label: "سعر البيع", type: "money" },
          {
            key: "margin",
            label: "الربح للوحدة",
            render: (r) => <span className="num">{money(costMap.get(r.id)?.unit_margin)}</span>,
            csv: (r) => toNum(costMap.get(r.id)?.unit_margin),
            tone: (r) => (toNum(costMap.get(r.id)?.unit_margin) < 0 ? "danger" : "success"),
            hideOnMobile: true,
          },
          { key: "stock", label: "المخزون", render: (r) => <span className="num">{qty(stockMap.get(r.id)?.stock)}</span>, csv: (r) => toNum(stockMap.get(r.id)?.stock) },
        ]}
      />
      {bomFor && <BomDialog product={bomFor} onClose={() => setBomFor(null)} />}
    </>
  );
}

function BomDialog({ product, onClose }: { product: Row; onClose: () => void }) {
  const { can } = useMe();
  return (
    <Dialog open onOpenChange={(o) => !o && onClose()}>
      <DialogContent dir="rtl" className="max-h-[95vh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle className="text-right">{product.id ? `المنتج «${product.name}»` : "منتج جديد"}</DialogTitle>
        </DialogHeader>
        <ProductCostingEditor product={product} withDetails canEdit={can("production")} onSaved={onClose} onCancel={onClose} />
      </DialogContent>
    </Dialog>
  );
}
