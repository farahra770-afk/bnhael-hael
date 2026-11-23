import { ImagePicker } from "./ItemImage";
import { useState } from "react";
import { Copy, Plus, Trash2 } from "lucide-react";
import { toast } from "sonner";
import { NativeSelect } from "@/components/erp/kit";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { db, errorMessage, useLookup, useRows, useRpc, type Row } from "@/lib/erp/db";
import { PRODUCT_KINDS, STAGES } from "@/lib/erp/labels";
import { money, toNum } from "@/lib/erp/format";
import { Tabs, TabsList, TabsTrigger, TabsContent } from "@/components/ui/tabs";
import { AssemblyLines, type AssemblyLine } from "./AssemblyLines";
import { assemblyLineError } from "@/lib/erp/production";
import { PRODUCT_ATTRS, buildProductName, type AttrKey } from "@/lib/erp/catalog";
import { QuickAddButton } from "./QuickAdd";
import { cn } from "@/lib/utils";

type BLine = { key: string; material_id: string; qty: string; stage: string };

/** Cost of one component line: qty is in usage units, material cost is per purchase unit. */
export function componentCost(qtyUsage: unknown, material: Row | undefined): number {
  if (!material) return 0;
  const factor = toNum(material.conversion_factor) || 1;
  return (toNum(qtyUsage) / factor) * toNum(material.unit_cost);
}

const UNITS = [
  { value: "قطعة", label: "قطعة" },
  { value: "طقم", label: "طقم" },
];

/** Edits a product card: details + components (BOM) + cost elements, saved together atomically. */
export function ProductCostingEditor({
  product,
  canEdit,
  withDetails = false,
  onSaved,
  onCancel,
}: {
  product: Row;
  canEdit: boolean;
  withDetails?: boolean;
  onSaved?: () => void;
  onCancel?: () => void;
}) {
  const isNew = !product.id;
  const materials = useRows("materials", { order: "name", ascending: true }).data ?? [];
  const products = useRows("products", { select: "id,name,active,kind", order: "name", ascending: true }).data ?? [];
  const productCosts = useRows("v_product_costs", { order: "code" }).data ?? [];
  const assembly = useRows("assembly_lines", { eq: { product_id: product.id ?? "00000000-0000-0000-0000-000000000000" }, order: "created_at" });
  const [assemblyLines, setAssemblyLines] = useState<AssemblyLine[] | null>(isNew ? [] : null);
  const [path, setPath] = useState("direct");
  const categories = useRows("product_categories", { select: "id,name", order: "name", ascending: true }).data ?? [];
  const branches = useRows("branches", { select: "id,name,active", order: "name", ascending: true }).data ?? [];
  const units = useLookup("units");
  const current = useRows("bom_lines", { eq: { product_id: product.id ?? "00000000-0000-0000-0000-000000000000" }, order: "created_at", ascending: true });
  const [lines, setLines] = useState<BLine[] | null>(isNew ? [] : null);
  const [info, setInfo] = useState({
    name: String(product.name ?? ""),
    kind: String(product.kind ?? "finished"),
    category_id: String(product.category_id ?? ""),
    size: String(product.size ?? ""),
    unit: String(product.unit ?? "قطعة"),
    branch_id: String(product.branch_id ?? ""),
    notes: String(product.notes ?? ""),
    active: product.active !== false,
  });
  const [attrs, setAttrs] = useState<Record<AttrKey, string>>({
    wood: String(product.wood ?? ""),
    model: String(product.model ?? ""),
    shape: String(product.shape ?? ""),
    color: String(product.color ?? ""),
  });
  // New products: pick several colors to create one item per color with the same recipe and costs.
  const [colors, setColors] = useState<string[]>([]);
  const options = useRows("product_options", { order: "name", ascending: true }).data ?? [];
  const catName = (id: string) => categories.find((c) => c.id === id)?.name ?? "";
  const autoFor = (color: string) => buildProductName(catName(info.category_id), { ...attrs, color });
  const [autoName, setAutoName] = useState(isNew);
  const shownColor = isNew ? (colors.length === 1 ? colors[0]! : "") : attrs.color;
  const displayName = autoName ? autoFor(shownColor) : info.name;
  const [image, setImage] = useState(String(product.image_url ?? ""));
  const [costs, setCosts] = useState({
    labor_cost: String(toNum(product.labor_cost)),
    overhead_cost: String(toNum(product.overhead_cost)),
    other_cost: String(toNum(product.other_cost)),
    sale_price: String(toNum(product.sale_price)),
  });
  const [copyFrom, setCopyFrom] = useState("");
  const save = useRpc<{ p: Row }>("save_product_full");

  const shown: BLine[] =
    lines ?? (current.data ?? []).map((l) => ({ key: l.id, material_id: l.material_id, qty: String(l.qty), stage: l.stage ?? "" }));
  const set = (next: BLine[]) => setLines(next);
  const matMap = new Map(materials.map((m) => [m.id, m]));
  const lineCost = (l: BLine) => componentCost(l.qty, matMap.get(l.material_id));
  const materialCost = shown.reduce((a, l) => a + lineCost(l), 0);
  const extra = toNum(costs.labor_cost) + toNum(costs.overhead_cost) + toNum(costs.other_cost);
  const shownAssembly = assemblyLines ?? (assembly.data ?? []).map((l) => ({ key: l.id, component_id: l.component_id, qty: String(l.qty) }));
  const assemblyCost = shownAssembly.reduce((total, l) => total + toNum(l.qty) * toNum(productCosts.find((c) => c.id === l.component_id)?.unit_cost), 0);
  const selectedCost = path === "assembly" && info.kind === "finished" ? assemblyCost : materialCost;
  const unitCost = selectedCost + extra;
  const margin = toNum(costs.sale_price) - unitCost;
  const unitName = info.unit || "وحدة";

  async function copyComponents() {
    if (!copyFrom) return;
    const { data, error } = await db.from("bom_lines").select("material_id,qty,stage").eq("product_id", copyFrom);
    if (error) return toast.error(errorMessage(error));
    if (!data?.length) return toast.error("المنتج المختار ليس له مكونات");
    set(data.map((l: Row) => ({ key: crypto.randomUUID(), material_id: l.material_id, qty: String(l.qty), stage: l.stage ?? "" })));
    toast.success("تم نسخ المكونات — راجعها ثم احفظ");
  }

  async function submit() {
    const baseName = displayName.trim();
    if (!baseName && !(isNew && colors.length > 1 && autoName)) return toast.error("اكتب اسم المنتج أو اختر نوعه وخصائصه");
    if (shown.some((l) => !l.material_id && toNum(l.qty) > 0)) return toast.error("يوجد سطر بكمية بدون اختيار المادة");
    const valid = shown.filter((l) => l.material_id);
    if (valid.some((l) => toNum(l.qty) <= 0)) return toast.error("كمية كل مادة يجب أن تكون أكبر من صفر");
    const keys = valid.map((l) => l.material_id + "|" + l.stage);
    if (new Set(keys).size !== keys.length) return toast.error("المادة مكررة في نفس المرحلة");
    const assemblyError = info.kind === "finished" ? assemblyLineError(shownAssembly) : null;
    if (assemblyError) return toast.error(assemblyError);
    if (Object.values(costs).some((v) => toNum(v) < 0)) return toast.error("التكاليف والسعر لا يمكن أن تكون سالبة");
    const variants = isNew && colors.length > 1 ? colors : [shownColor];
    const nameFor = (color: string) => (autoName ? autoFor(color) : variants.length > 1 ? `${baseName} - ${color}` : baseName);
    if (variants.some((c) => !nameFor(c).trim())) return toast.error("اكتب اسم المنتج أو اختر نوعه");
    if (variants.length > 1) {
      try {
        for (const color of variants) await save.mutateAsync({ p: payload(nameFor(color), color) });
        toast.success(`تم إنشاء ${variants.length} منتجات — منتج لكل لون بنفس المكونات والتكلفة`);
        onSaved?.();
      } catch (e) {
        toast.error(errorMessage(e));
      }
      return;
    }
    save.mutate(
      { p: payload(nameFor(variants[0]!), variants[0]!) },
      {
        onSuccess: () => {
          toast.success(isNew ? "تم إنشاء المنتج مع مكوناته" : "تم حفظ المنتج ومكوناته");
          if (!isNew) setLines(null);
          onSaved?.();
        },
        onError: (e) => toast.error(errorMessage(e)),
      },
    );
  }

  function payload(name: string, color: string): Row {
    const valid = shown.filter((l) => l.material_id);
    return {
          id: product.id ?? null,
          ...info,
          ...attrs,
          color,
          name: name.trim(),
          ...(withDetails ? { image_url: image } : {}),
          labor_cost: toNum(costs.labor_cost),
          overhead_cost: toNum(costs.overhead_cost),
          other_cost: toNum(costs.other_cost),
          sale_price: toNum(costs.sale_price),
          lines: valid.map((l) => ({ material_id: l.material_id, qty: toNum(l.qty), stage: l.stage })),
          assembly_lines: info.kind === "finished" ? shownAssembly.map((l) => ({ component_id: l.component_id, qty: toNum(l.qty) })) : [],
    };
  }

  if (!isNew && (current.isLoading || assembly.isLoading)) return <p className="py-6 text-center text-sm text-muted-foreground">جارٍ التحميل…</p>;
  if (current.error || assembly.error) return <p role="alert" className="py-4 text-destructive">{errorMessage(current.error ?? assembly.error)}</p>;

  return (
    <div className="space-y-4">
      {withDetails && (
        <section className="space-y-2">
          <h3 className="font-bold">1. بيانات المنتج</h3>
          <div className="space-y-1">
            <span className="block text-xs text-muted-foreground">صورة المنتج</span>
            <ImagePicker value={image} disabled={!canEdit} onChange={setImage} />
          </div>
          <div className="rounded-xl border bg-muted/30 p-2.5">
            <div className="mb-2 text-xs font-bold text-muted-foreground">التصنيف: النوع ← الخشب ← الصنف ← الشكل ← اللون</div>
            <div className="grid grid-cols-2 gap-2">
              <div className="col-span-2 space-y-1">
                <div className="flex items-center justify-between">
                  <span className="block text-xs text-muted-foreground">نوع المنتج (دولاب ملابس، سرير، تسريحة…)</span>
                  {canEdit && <QuickAddButton kind="product_categories" onCreated={(r) => setInfo({ ...info, category_id: r.id })} />}
                </div>
                <NativeSelect aria-label="نوع المنتج" value={info.category_id} disabled={!canEdit} placeholder="—" options={categories.map((c) => ({ value: c.id, label: c.name }))} onChange={(v) => setInfo({ ...info, category_id: v })} />
              </div>
              {PRODUCT_ATTRS.filter((a) => a.key !== "color" || !isNew).map((a) => {
                const list = options.filter((o) => o.kind === a.key).map((o) => ({ value: o.name, label: o.name }));
                if (attrs[a.key] && !list.some((o) => o.value === attrs[a.key])) list.unshift({ value: attrs[a.key], label: attrs[a.key] });
                return (
                  <div key={a.key} className="space-y-1">
                    <div className="flex items-center justify-between gap-1">
                      <span className="block text-xs text-muted-foreground">{a.label}</span>
                      {canEdit && <QuickAddButton kind={`option:${a.key}`} className="h-auto p-0 text-[11px] font-bold" onCreated={(r) => setAttrs((x) => ({ ...x, [a.key]: r.name }))} />}
                    </div>
                    <NativeSelect aria-label={a.label} value={attrs[a.key]} disabled={!canEdit} placeholder="—" options={list} onChange={(v) => setAttrs((x) => ({ ...x, [a.key]: v }))} />
                  </div>
                );
              })}
            </div>
            {isNew && (
              <div className="mt-2 space-y-1">
                <div className="flex items-center justify-between gap-1">
                  <span className="block text-xs text-muted-foreground">الألوان — اختر لوناً أو أكثر (يُنشأ منتج مستقل لكل لون)</span>
                  {canEdit && <QuickAddButton kind="option:color" className="h-auto p-0 text-[11px] font-bold" onCreated={(r) => setColors((c) => [...c, r.name])} />}
                </div>
                <div className="flex flex-wrap gap-1.5">
                  {options.filter((o) => o.kind === "color").length === 0 && <span className="text-xs text-muted-foreground">لا توجد ألوان بعد — أضف لوناً.</span>}
                  {options
                    .filter((o) => o.kind === "color")
                    .map((o) => {
                      const on = colors.includes(o.name);
                      return (
                        <button
                          key={o.id}
                          type="button"
                          aria-pressed={on}
                          disabled={!canEdit}
                          onClick={() => setColors((c) => (on ? c.filter((x) => x !== o.name) : [...c, o.name]))}
                          className={cn("min-h-9 rounded-full border px-3 text-sm font-semibold transition-colors", on ? "border-primary bg-primary text-primary-foreground" : "bg-card hover:bg-secondary")}
                        >
                          {o.name}
                        </button>
                      );
                    })}
                </div>
              </div>
            )}
          </div>
          <label className="block space-y-1">
            <span className="flex items-center justify-between text-xs text-muted-foreground">
              <span>اسم المنتج *</span>
              <span className="flex items-center gap-1.5">
                <input type="checkbox" className="size-4" checked={autoName} disabled={!canEdit} onChange={(e) => { setAutoName(e.target.checked); if (!e.target.checked) setInfo({ ...info, name: displayName }); }} />
                تسمية تلقائية من التصنيف
              </span>
            </span>
            <Input className="h-10" disabled={!canEdit} value={isNew && colors.length > 1 && autoName ? `${autoFor("…")} (${colors.length} ألوان)` : displayName} readOnly={autoName} onChange={(e) => setInfo({ ...info, name: e.target.value })} />
          </label>
          <div className="grid grid-cols-2 gap-2">
            <label className="space-y-1">
              <span className="block text-xs text-muted-foreground">المقاس</span>
              <Input className="h-10" disabled={!canEdit} value={info.size} onChange={(e) => setInfo({ ...info, size: e.target.value })} />
            </label>
            <label className="space-y-1">
              <span className="block text-xs text-muted-foreground">النوع</span>
              <NativeSelect value={info.kind} disabled={!canEdit} options={PRODUCT_KINDS} onChange={(v) => setInfo({ ...info, kind: v || "finished" })} />
            </label>
            <label className="space-y-1">
              <span className="block text-xs text-muted-foreground">الوحدة</span>
              <NativeSelect value={info.unit} disabled={!canEdit} options={UNITS} onChange={(v) => setInfo({ ...info, unit: v || "قطعة" })} />
            </label>
            <label className="col-span-2 space-y-1">
              <span className="block text-xs text-muted-foreground">الفرع الأساسي</span>
              <NativeSelect value={info.branch_id} disabled={!canEdit} placeholder="—" options={branches.filter((b) => b.active !== false || b.id === info.branch_id).map((b) => ({ value: b.id, label: b.name }))} onChange={(v) => setInfo({ ...info, branch_id: v })} />
            </label>
          </div>
          {!isNew && (
            <label className="flex items-center gap-2 text-sm">
              <input type="checkbox" checked={info.active} disabled={!canEdit} onChange={(e) => setInfo({ ...info, active: e.target.checked })} /> منتج نشط
            </label>
          )}
        </section>
      )}
      <Tabs value={info.kind === "finished" ? path : "direct"} onValueChange={setPath}>
        <TabsList className="mb-3 flex h-auto flex-wrap justify-start">
          <TabsTrigger value="direct">المواد الأولية — تصنيع مباشر</TabsTrigger>
          {info.kind === "finished" && <TabsTrigger value="assembly">القطع النصف مصنعة — تجميع</TabsTrigger>}
        </TabsList>
        <TabsContent value="direct">
      <section className="space-y-2">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 className="font-bold">{withDetails ? "2. " : ""}المواد المكوّنة لكل {unitName}</h3>
          <span className="text-xs text-muted-foreground">{shown.filter((l) => l.material_id).length} مادة</span>
        </div>

        {shown.length === 0 && (
          <p className="rounded-lg border border-dashed p-4 text-center text-sm text-muted-foreground">
            لم تُضف مواد بعد. اضغط «إضافة مادة» وأدخل الكمية التي يحتاجها المنتج الواحد.
          </p>
        )}

        {shown.map((l, i) => {
          const m = matMap.get(l.material_id);
          return (
            <div key={l.key} className="space-y-2 rounded-lg border bg-muted/30 p-2">
              <div className="flex items-center gap-2">
                <span className="num grid size-6 shrink-0 place-items-center rounded-full bg-primary text-[11px] font-bold text-primary-foreground">{i + 1}</span>
                <NativeSelect
                  aria-label="المادة"
                  className="flex-1"
                  value={l.material_id}
                  disabled={!canEdit}
                  placeholder="اختر المادة"
                  options={materials.filter((x) => (x.active && x.tracking !== "bulk") || x.id === l.material_id).map((x) => ({ value: x.id, label: x.name }))}
                  onChange={(v) => set(shown.map((y) => (y.key === l.key ? { ...y, material_id: v, stage: y.stage || matMap.get(v)?.stage || "" } : y)))}
                />
                {canEdit && (
                  <Button type="button" variant="ghost" size="icon" className="size-9 shrink-0 text-destructive" aria-label="حذف المادة" onClick={() => set(shown.filter((y) => y.key !== l.key))}>
                    <Trash2 />
                  </Button>
                )}
              </div>
              <div className="grid grid-cols-2 gap-2 sm:grid-cols-3">
                <label className="space-y-1">
                  <span className="block text-[11px] text-muted-foreground">الكمية ({m ? units.get(m.usage_unit_id) ?? "وحدة الاستخدام" : "وحدة الاستخدام"})</span>
                  <Input type="number" inputMode="decimal" min={0} step="any" className="h-10" disabled={!canEdit} value={l.qty} onChange={(e) => set(shown.map((y) => (y.key === l.key ? { ...y, qty: e.target.value } : y)))} />
                </label>
                <label className="space-y-1">
                  <span className="block text-[11px] text-muted-foreground">المرحلة</span>
                  <NativeSelect value={l.stage} disabled={!canEdit} placeholder="—" options={STAGES} onChange={(v) => set(shown.map((y) => (y.key === l.key ? { ...y, stage: v } : y)))} />
                </label>
                <div className="col-span-2 flex items-end justify-between rounded-md bg-card px-2 py-1.5 text-xs sm:col-span-1 sm:flex-col sm:items-start">
                  <span className="text-muted-foreground">
                    {m ? `سعر ${units.get(m.purchase_unit_id) ?? "الوحدة"}: ${money(m.unit_cost)}` : "التكلفة"}
                  </span>
                  <span className="num text-sm font-bold">{money(lineCost(l))}</span>
                </div>
              </div>
              {m && toNum(m.unit_cost) === 0 && <p className="text-[11px] text-warning">سعر هذه المادة صفر — حدّث سعرها في شاشة المواد أو الأرصدة الافتتاحية.</p>}
            </div>
          );
        })}

        {canEdit && (
          <div className="flex flex-wrap items-center gap-2">
            <Button type="button" variant="soft" size="sm" onClick={() => set([...shown, { key: crypto.randomUUID(), material_id: "", qty: "", stage: "" }])}>
              <Plus /> إضافة مادة
            </Button>
            <div className="flex min-w-[200px] flex-1 items-center gap-1">
              <NativeSelect
                aria-label="نسخ المكونات من منتج"
                className="h-9 flex-1 text-xs"
                value={copyFrom}
                placeholder="نسخ المكونات من منتج آخر…"
                options={products.filter((x) => x.id !== product.id).map((x) => ({ value: x.id, label: x.name }))}
                onChange={setCopyFrom}
              />
              <Button type="button" variant="outline" size="sm" disabled={!copyFrom} onClick={copyComponents}>
                <Copy /> نسخ
              </Button>
            </div>
          </div>
        )}
      </section>

        </TabsContent>
        <TabsContent value="assembly">
          <AssemblyLines lines={shownAssembly} onChange={setAssemblyLines} products={products.filter((p) => p.id !== product.id)} costs={productCosts} disabled={!canEdit} />
        </TabsContent>
      </Tabs>
      <section className="space-y-2">
        <h3 className="font-bold">تكاليف أخرى لكل {product.unit ?? "وحدة"}</h3>
        <div className="grid grid-cols-2 gap-2">
          <CostInput label="تكلفة العمالة" value={costs.labor_cost} disabled={!canEdit} onChange={(v) => setCosts({ ...costs, labor_cost: v })} />
          <CostInput label="مصروف صناعي" value={costs.overhead_cost} disabled={!canEdit} onChange={(v) => setCosts({ ...costs, overhead_cost: v })} />
          <CostInput label="تكلفة أخرى" value={costs.other_cost} disabled={!canEdit} onChange={(v) => setCosts({ ...costs, other_cost: v })} />
          <CostInput label="سعر البيع" value={costs.sale_price} disabled={!canEdit} onChange={(v) => setCosts({ ...costs, sale_price: v })} />
        </div>
      </section>

      <div className="rounded-xl border bg-secondary/60 p-3 text-sm">
        <Line l={path === "assembly" && info.kind === "finished" ? "تكلفة قطع التجميع" : "تكلفة المواد"} v={selectedCost} />
        <Line l="العمالة + المصروف الصناعي + أخرى" v={extra} />
        <Line l="تكلفة الوحدة الكاملة" v={unitCost} strong />
        <Line l="سعر البيع" v={toNum(costs.sale_price)} />
        <Line l="الربح المتوقع للوحدة" v={margin} strong />
        {toNum(costs.sale_price) > 0 && (
          <p className="pt-1 text-left text-xs text-muted-foreground">
            نسبة الربح من سعر البيع: <span className="num font-bold">{((margin / toNum(costs.sale_price)) * 100).toFixed(1)}%</span>
          </p>
        )}
      </div>

      {canEdit && (
        <div className="flex flex-wrap gap-2">
          <Button onClick={submit} disabled={save.isPending}>
            {save.isPending ? "جارٍ الحفظ…" : isNew && colors.length > 1 ? `حفظ ${colors.length} منتجات (لكل لون)` : "حفظ المكونات والتكلفة"}
          </Button>
          {onCancel && (
            <Button variant="outline" onClick={onCancel}>
              إغلاق
            </Button>
          )}
        </div>
      )}
    </div>
  );
}

function CostInput({ label, value, onChange, disabled }: { label: string; value: string; onChange: (v: string) => void; disabled?: boolean }) {
  return (
    <label className="space-y-1">
      <span className="block text-xs text-muted-foreground">{label}</span>
      <Input type="number" inputMode="decimal" min={0} step="any" className="h-10" disabled={disabled} value={value} onChange={(e) => onChange(e.target.value)} />
    </label>
  );
}

function Line({ l, v, strong }: { l: string; v: number; strong?: boolean }) {
  return (
    <div className={`flex justify-between py-1 ${strong ? "border-t pt-2 font-extrabold" : ""}`}>
      <span className="text-muted-foreground">{l}</span>
      <span className={`num font-bold ${v < 0 ? "text-destructive" : ""}`}>{money(v)}</span>
    </div>
  );
}
