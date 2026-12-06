import { useState } from "react";
import { toast } from "sonner";
import { Dialog, DialogContent, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { FormFields, defaultValues, fieldErrors, toPayload, type FieldDef } from "./form";
import { MaterialLinesEditor, type MaterialLine } from "./MaterialLinesEditor";
import { db, errorMessage, useRpc, useRows, type Row } from "@/lib/erp/db";
import { money, today, toNum } from "@/lib/erp/format";
import { SERVICE_KINDS, SERVICE_STATUSES } from "@/lib/erp/labels";
import { isQueued } from "@/lib/erp/outbox";

const fields: FieldDef[] = [
  { name: "date", label: "التاريخ", type: "date", required: true, default: today },
  { name: "customer_id", label: "العميل", type: "ref", ref: "customers", required: true, quickAdd: "customers" },
  { name: "kind", label: "النوع", type: "select", options: SERVICE_KINDS, default: "renovation", required: true },
  { name: "branch_id", label: "الفرع", type: "ref", ref: "branches" },
  { name: "item_description", label: "القطعة", required: true, full: true },
  { name: "work_description", label: "العمل المطلوب", type: "textarea", full: true },
  { name: "price", label: "سعر الخدمة", type: "number", min: 0, required: true },
  { name: "labor_cost", label: "أجور العمل (تكلفة)", type: "number", min: 0, default: 0 },
  { name: "status", label: "الحالة", type: "select", options: SERVICE_STATUSES, default: "received", required: true },
  { name: "delivery_date", label: "تاريخ التسليم", type: "date" },
  { name: "notes", label: "ملاحظات", type: "textarea", full: true },
];
const EMPTY_ORDER = "00000000-0000-0000-0000-000000000000";

/** Atomic maintenance order + consumed materials, without taking ownership of the customer's item. */
export function ServiceOrderDialog({ order, onClose }: { order: Row | null; onClose: () => void }) {
  const editing = !!order?.id;
  const save = useRpc<{ p: Row }>("save_service_order");
  const existing = useRows("service_order_materials", { eq: { order_id: order?.id ?? EMPTY_ORDER }, order: "created_at", ascending: true, enabled: editing });
  const materials = useRows("v_material_stock", { order: "name", ascending: true }).data ?? [];
  const [values, setValues] = useState<Row>(() => ({ ...defaultValues(fields), ...(order ?? {}) }));
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [lines, setLines] = useState<MaterialLine[] | null>(editing ? null : []);

  function submit() {
    if (save.isPending) return;
    const errs = fieldErrors(fields, values);
    setErrors(errs);
    if (Object.keys(errs).length) return toast.error("أكمل الحقول المطلوبة");
    const shown = lines ?? (existing.data ?? []).map((m) => ({ key: m.id, material_id: m.material_id, qty: String(m.qty) }));
    if (shown.some((l) => !l.material_id || toNum(l.qty) <= 0)) return toast.error("كل مادة تحتاج اسماً وكمية أكبر من صفر");
    const payload = { ...toPayload(fields, values), id: order?.id ?? null, materials: shown.map((l) => ({ material_id: l.material_id, qty: toNum(l.qty) })) };
    save.mutate({ p: payload }, {
      onSuccess: (result) => { toast.success(isQueued(result) ? "حُفظ أمر الصيانة على الجهاز — معلّق للمزامنة" : "تم حفظ أمر الصيانة والمواد"); onClose(); },
      onError: (e) => toast.error(errorMessage(e)),
    });
  }

  const shown = lines ?? (existing.data ?? []).map((m) => ({ key: m.id, material_id: m.material_id, qty: String(m.qty) }));
  const materialCost = shown.reduce((a, l) => {
    const m = materials.find((x) => x.id === l.material_id);
    return a + toNum(l.qty) / (toNum(m?.conversion_factor) || 1) * toNum(m?.unit_cost);
  }, 0);
  return (
    <Dialog open onOpenChange={(open) => !open && !save.isPending && onClose()}>
      <DialogContent dir="rtl" className="max-h-[94vh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader><DialogTitle className="text-right">{editing ? `تعديل ${order?.code}` : "أمر صيانة وتجديد جديد"}</DialogTitle></DialogHeader>
        <form noValidate onSubmit={(e) => { e.preventDefault(); submit(); }} className="space-y-4">
          <FormFields fields={fields} values={values} errors={errors} onChange={(name, value) => { setValues((v) => ({ ...v, [name]: value })); setErrors((e) => ({ ...e, [name]: "" })); }} />
          <MaterialLinesEditor lines={shown} onChange={setLines} addLabel="إضافة مادة صيانة" />
          <p className="rounded-lg bg-secondary/60 p-3 text-sm">التكلفة التقديرية: <b className="num">{money(materialCost + toNum(values.labor_cost))}</b> · سعر الخدمة: <b className="num">{money(values.price)}</b> · لا تُضاف قطعة العميل إلى المخزون.</p>
          <DialogFooter className="gap-2 sm:justify-start">
            <Button type="submit" disabled={save.isPending || (editing && existing.isLoading)}>{save.isPending ? "جارٍ الحفظ…" : "حفظ الأمر والمواد"}</Button>
            <Button type="button" variant="outline" onClick={onClose} disabled={save.isPending}>إلغاء</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

export async function loadServiceOrder(id: string): Promise<Row> {
  const { data, error } = await db.from("service_orders").select("*").eq("id", id).maybeSingle();
  if (error) throw error;
  if (!data) throw new Error("أمر الصيانة غير موجود");
  return data as Row;
}
