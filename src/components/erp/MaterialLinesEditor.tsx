import { Plus, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { NativeSelect } from "./kit";
import { useLookup, useRows, type Row } from "@/lib/erp/db";
import { money, qty, toNum } from "@/lib/erp/format";

export type MaterialLine = { key: string; material_id: string; qty: string };

/** Shared material picker: quantities are usage units, and cost uses purchase-unit conversion. */
export function MaterialLinesEditor({ lines, onChange, filter, addLabel = "إضافة مادة", disabled = false }: {
  lines: MaterialLine[];
  onChange: (lines: MaterialLine[]) => void;
  filter?: (material: Row) => boolean;
  addLabel?: string;
  disabled?: boolean;
}) {
  const materials = useRows("v_material_stock", { order: "name", ascending: true }).data ?? [];
  const units = useLookup("units");
  const matMap = new Map(materials.map((m) => [m.id, m]));
  const lineCost = (line: MaterialLine) => {
    const m = matMap.get(line.material_id);
    return m ? toNum(line.qty) / (toNum(m.conversion_factor) || 1) * toNum(m.unit_cost) : 0;
  };
  const setLine = (key: string, patch: Partial<MaterialLine>) => onChange(lines.map((l) => l.key === key ? { ...l, ...patch } : l));
  const total = lines.reduce((a, l) => a + lineCost(l), 0);

  return (
    <section className="space-y-2 rounded-lg border bg-muted/20 p-3">
      <div className="flex items-center justify-between">
        <h3 className="text-sm font-bold">المواد المصروفة</h3>
        <span className="text-xs text-muted-foreground">{lines.length} مادة</span>
      </div>
      {lines.length === 0 && <p className="rounded-lg border border-dashed p-3 text-center text-sm text-muted-foreground">أضف المواد المستخدمة؛ تُخصم تلقائياً من مخزون المواد عند الحفظ.</p>}
      {lines.map((line, i) => {
        const material = matMap.get(line.material_id);
        return (
          <div key={line.key} className="grid grid-cols-2 items-end gap-2 rounded-lg border bg-card p-2 sm:grid-cols-[1fr_120px_110px_auto]">
            <label className="col-span-2 space-y-1 sm:col-span-1">
              <span className="block text-[11px] text-muted-foreground">{i + 1}. المادة</span>
              <NativeSelect aria-label={`المادة ${i + 1}`} value={line.material_id} disabled={disabled} placeholder="اختر المادة" options={materials.filter((m) => (m.active !== false && (!filter || filter(m))) || m.id === line.material_id).map((m) => ({ value: m.id, label: `${m.name} — متاح ${qty(toNum(m.stock) * (toNum(m.conversion_factor) || 1))} ${units.get(m.usage_unit_id) ?? ""}` }))} onChange={(v) => setLine(line.key, { material_id: v })} />
            </label>
            <label className="space-y-1">
              <span className="block text-[11px] text-muted-foreground">الكمية ({material ? units.get(material.usage_unit_id) ?? "وحدة" : "وحدة"})</span>
              <Input aria-label={`كمية المادة ${i + 1}`} type="number" inputMode="decimal" min={0} step="any" disabled={disabled} value={line.qty} onChange={(e) => setLine(line.key, { qty: e.target.value })} />
            </label>
            <div className="num pb-2 text-sm font-bold">{money(lineCost(line))}</div>
            {!disabled && <Button type="button" variant="ghost" size="icon" className="size-9 text-destructive" aria-label={`حذف المادة ${i + 1}`} onClick={() => onChange(lines.filter((l) => l.key !== line.key))}><Trash2 /></Button>}
          </div>
        );
      })}
      {!disabled && <Button type="button" variant="soft" size="sm" onClick={() => onChange([...lines, { key: crypto.randomUUID(), material_id: "", qty: "" }])}><Plus /> {addLabel}</Button>}
      <div className="rounded-lg bg-secondary/60 p-2 text-sm">تكلفة المواد: <b className="num">{money(total)}</b></div>
    </section>
  );
}
