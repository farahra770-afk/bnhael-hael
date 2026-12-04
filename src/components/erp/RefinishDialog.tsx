import { useMemo, useState } from "react";
import { Palette } from "lucide-react";
import { toast } from "sonner";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { NativeSelect } from "./kit";
import { MaterialLinesEditor, type MaterialLine } from "./MaterialLinesEditor";
import { QuickAddButton } from "./QuickAdd";
import { errorMessage, useRpc, useRows, type Row } from "@/lib/erp/db";
import { qty, today, toNum } from "@/lib/erp/format";
import { materialFitsDepartment, variantName } from "@/lib/erp/production";
import { isQueued } from "@/lib/erp/outbox";

/** Moves a finished colored item out of stock, consumes new paint, then returns it completed in the new color. */
export function RefinishDialog({ open, onClose }: { open: boolean; onClose: () => void }) {
  const stock = useRows("v_product_branch_stock", { order: "name", ascending: true }).data ?? [];
  const options = useRows("product_options", { order: "name", ascending: true }).data ?? [];
  const save = useRpc<{ p: Row }>("save_production_order");
  const [sourceKey, setSourceKey] = useState("");
  const [quantity, setQuantity] = useState("1");
  const [color, setColor] = useState("");
  const [lines, setLines] = useState<MaterialLine[]>([]);
  const sources = useMemo((): (Row & { value: string; label: string })[] => stock.filter((r) => r.base_product_id && r.kind === "finished" && r.active !== false && toNum(r.stock) > 0).map((r) => ({
    ...r, value: `${r.product_id}|${r.branch_id ?? ""}`,
    label: `${r.name} — ${r.branch_name ?? "المخزن العام"} [متاح ${qty(r.stock)}]`,
  })), [stock]);
  const source = sources.find((r) => r.value === sourceKey);
  const colors = options.filter((o) => o.kind === "color").map((o) => ({ value: o.name, label: o.name }));

  function submit() {
    if (!source) return toast.error("اختر المنتج المدهون وموقعه");
    if (toNum(quantity) <= 0 || toNum(quantity) > toNum(source.stock)) return toast.error(`الكمية يجب أن تكون بين 1 و${qty(source.stock)}`);
    if (!color) return toast.error("اختر اللون الجديد");
    if (color === source.color) return toast.error("اختر لوناً مختلفاً عن اللون الحالي");
    if (lines.some((l) => !l.material_id || toNum(l.qty) <= 0)) return toast.error("كل مادة تحتاج اسماً وكمية أكبر من صفر");
    save.mutate({ p: {
      date: today(), department: "painting", product_id: source.base_product_id,
      source_product_id: source.product_id, branch_id: source.branch_id,
      qty: toNum(quantity), color, status: "completed", stage: "تشطيب نهائي",
      notes: `إعادة تشطيب وتعديل اللون من «${source.color}» إلى «${color}»`,
      materials: lines.map((l) => ({ material_id: l.material_id, qty: toNum(l.qty), stage: "دهان وتلوين" })),
    } }, {
      onSuccess: (result) => {
        toast.success(isQueued(result) ? "حُفظت إعادة التشطيب على الجهاز — معلّقة للمزامنة" : "تم تعديل اللون وإرجاع الكمية للمخزون التام");
        onClose();
      },
      onError: (e) => toast.error(errorMessage(e)),
    });
  }

  return (
    <Dialog open={open} onOpenChange={(o) => !o && !save.isPending && onClose()}>
      <DialogContent dir="rtl" className="max-h-[94vh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle className="text-right">إعادة تشطيب / تعديل لون منتج جاهز</DialogTitle>
          <DialogDescription className="text-right">تُسحب الكمية من اللون القديم فوراً، وتُحمّل مواد الدهان الجديدة، ثم تعود للمخزون باللون الجديد.</DialogDescription>
        </DialogHeader>
        <div className="space-y-4">
          <label className="block space-y-1">
            <span className="text-xs font-semibold text-muted-foreground">المنتج التام والموقع *</span>
            <NativeSelect aria-label="المنتج المراد تعديل لونه" value={sourceKey} onChange={setSourceKey} placeholder={sources.length ? "اختر المنتج المدهون" : "لا يوجد مخزون تام ملوّن متاح"} options={sources} />
          </label>
          <div className="grid gap-3 sm:grid-cols-2">
            <label className="block space-y-1"><span className="text-xs font-semibold text-muted-foreground">الكمية *</span><Input aria-label="كمية إعادة التشطيب" type="number" min={0} max={source?.stock} step="any" value={quantity} onChange={(e) => setQuantity(e.target.value)} /></label>
            <div className="space-y-1">
              <div className="flex items-center justify-between"><span className="text-xs font-semibold text-muted-foreground">اللون الجديد *</span><QuickAddButton kind="option:color" className="h-auto p-0 text-[11px]" onCreated={(r) => setColor(r.name)} /></div>
              <NativeSelect aria-label="اللون الجديد" value={color} onChange={setColor} placeholder="اختر اللون" options={colors} />
            </div>
          </div>
          {source && color && <p className="rounded-lg bg-gold-soft p-3 text-sm"><Palette className="ml-1 inline size-4" /> سيصبح الرصيد الجديد: <b>{variantName(source.name.replace(` - ${source.color}`, ""), null, color)}</b> في {source.branch_name ?? "المخزن العام"}.</p>}
          <MaterialLinesEditor lines={lines} onChange={setLines} filter={(m) => materialFitsDepartment(m, "painting")} addLabel="إضافة مادة دهان" />
          <p className="rounded-lg bg-secondary/60 p-3 text-sm text-muted-foreground">تُحفظ تكلفة المواد على أمر إعادة التشطيب وتظهر تفصيلياً في تقرير الإنتاج.</p>
        </div>
        <DialogFooter className="gap-2 sm:justify-start">
          <Button variant="gold" onClick={submit} disabled={save.isPending || !sources.length}>{save.isPending ? "جارٍ الحفظ…" : "تنفيذ تعديل اللون"}</Button>
          <Button variant="outline" onClick={onClose} disabled={save.isPending}>إلغاء</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
