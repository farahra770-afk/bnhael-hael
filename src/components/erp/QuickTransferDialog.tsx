import { useEffect, useMemo, useState } from "react";
import { ArrowLeftRight, Loader2 } from "lucide-react";
import { toast } from "sonner";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { NativeSelect } from "./kit";
import { errorMessage, useSaveRow, type Row } from "@/lib/erp/db";
import { qty, today } from "@/lib/erp/format";
import { transferDestinations, transferQtyError } from "@/lib/erp/inventory-ops";

/** One-step branch transfer from an inventory row; uses the offline-aware save hook. */
export function QuickTransferDialog({ row, branches, onClose }: { row: Row | null; branches: Row[]; onClose: () => void }) {
  const save = useSaveRow("product_transfers");
  const [destination, setDestination] = useState("");
  const [quantity, setQuantity] = useState("1");
  const options = useMemo(() => row ? transferDestinations(String(row.branch_id ?? ""), branches.filter((b) => b.active !== false).map((b) => ({ id: b.id, name: b.name, kind: b.kind }))) : [], [row, branches]);
  useEffect(() => {
    setDestination(options.length === 1 ? options[0]!.id : "");
    setQuantity("1");
  }, [row]); // eslint-disable-line react-hooks/exhaustive-deps

  function submit() {
    if (!row || save.isPending) return;
    const error = transferQtyError(quantity, row.stock, destination);
    if (error) return toast.error(error);
    save.mutate({
      date: today(), product_id: row.product_id, from_branch_id: row.branch_id,
      to_branch_id: destination, qty: Number(quantity), notes: "تحويل سريع بين المعرض والورشة",
    }, {
      onSuccess: (saved) => {
        toast.success(saved?.__queued ? "حُفظ التحويل على الجهاز — معلّق للمزامنة" : "تم تحويل الكمية بنجاح");
        onClose();
      },
      onError: (e) => toast.error(errorMessage(e)),
    });
  }

  const source = branches.find((b) => b.id === row?.branch_id)?.name ?? "المخزن العام";
  return (
    <Dialog open={!!row} onOpenChange={(open) => !open && !save.isPending && onClose()}>
      <DialogContent dir="rtl" className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="text-right">تحويل سريع بين المعرض والورشة</DialogTitle>
          <DialogDescription className="text-right">{row?.name}</DialogDescription>
        </DialogHeader>
        <div className="space-y-3">
          <p className="rounded-lg bg-secondary/60 p-3 text-sm">من <b>{source}</b> · المتاح <b className="num">{qty(row?.stock)}</b></p>
          <label className="block space-y-1">
            <span className="text-xs font-semibold text-muted-foreground">إلى</span>
            <NativeSelect aria-label="المخزن المحوّل إليه" value={destination} onChange={setDestination} placeholder={options.length ? "اختر المخزن" : "أضف معرضاً أو ورشة أخرى أولاً"} options={options.map((b) => ({ value: b.id, label: `${b.name} — ${b.kind === "showroom" ? "صالة العرض" : "مستودع الورشة"}` }))} />
          </label>
          <label className="block space-y-1">
            <span className="text-xs font-semibold text-muted-foreground">الكمية</span>
            <Input aria-label="كمية التحويل" type="number" inputMode="decimal" min={0} max={row?.stock} step="any" value={quantity} onChange={(e) => setQuantity(e.target.value)} autoFocus />
          </label>
        </div>
        <DialogFooter className="gap-2 sm:justify-start">
          <Button variant="gold" onClick={submit} disabled={save.isPending || !options.length}>
            {save.isPending ? <Loader2 className="animate-spin" /> : <ArrowLeftRight />} {save.isPending ? "جارٍ التحويل…" : "تحويل الآن"}
          </Button>
          <Button variant="outline" onClick={onClose} disabled={save.isPending}>إلغاء</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
