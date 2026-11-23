import { createFileRoute } from "@tanstack/react-router";
import { useMemo, useState } from "react";
import { Pencil, Plus, Printer, Trash2 } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Dialog, DialogContent, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Badge, DataList, NativeSelect, PageHeader, PeriodFilter, RefFilter, SearchBox, StatCard, StatGrid, Toolbar, usePeriod, useUrlSearch } from "@/components/erp/kit";
import { RefSelect } from "@/components/erp/form";
import { LineItems, TotalsBox, linesTotal, newLine, type Line } from "@/components/erp/LineItems";
import { useDeleteFlow } from "@/components/erp/CrudPage";
import { db, errorMessage, useRows, useRpc, type Row } from "@/lib/erp/db";
import { fmtDate, inRange, money, qty, sum, today, toNum } from "@/lib/erp/format";
import { SALE_STATUSES, SALE_STATUS_LABEL, SALE_STATUS_TONE, SALE_TYPES, SALE_TYPE_LABEL, accountLabel } from "@/lib/erp/labels";
import { useMe, useSettings } from "@/hooks/use-me";
import { isSellable } from "@/lib/erp/production";
import { ProgramLogo } from "@/components/erp/ProgramLogo";
import { QuickAddButton } from "@/components/erp/QuickAdd";

export const Route = createFileRoute("/_authenticated/sales/invoices")({
  head: () => ({
    meta: [
      { title: "فواتير البيع — المحاسب الذكي" },
      { name: "description", content: "فواتير البيع ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:title", content: "فواتير البيع — المحاسب الذكي" },
      { property: "og:description", content: "فواتير البيع ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: SalesInvoices,
});

type Header = {
  id?: string;
  code?: string;
  date: string;
  branch_id: string;
  customer_id: string;
  sale_type: string;
  delivery_date: string;
  account_id: string;
  discount: string;
  paid: string;
  status: string;
  notes: string;
};

const emptyHeader = (): Header => ({
  date: today(),
  branch_id: "",
  customer_id: "",
  sale_type: "ready",
  delivery_date: "",
  account_id: "",
  discount: "",
  paid: "",
  status: "",
  notes: "",
});

function SalesInvoices() {
  const { can, canDelete } = useMe();
  const writable = can("sales");
  const list = useRows("v_sales_invoices", { order: "date" });
  const period = usePeriod("month");
  const [search, setSearch] = useState("");
  useUrlSearch((q) => {
    setSearch(q);
    period.setState({ ...period.state, period: "all" });
  });
  const [branch, setBranch] = useState("");
  const [type, setType] = useState("");
  const [editor, setEditor] = useState<{ header: Header; lines: Line[] } | null>(null);
  const [printing, setPrinting] = useState<Row | null>(null);
  const del = useDeleteFlow("sales_invoices");

  const rows = useMemo(() => {
    const s = search.trim().toLowerCase();
    return (list.data ?? []).filter(
      (r) =>
        inRange(r.date, period.range) &&
        (!branch || r.branch_id === branch) &&
        (!type || r.sale_type === type) &&
        (!s || [r.code, r.customer_name, r.notes].some((x) => String(x ?? "").toLowerCase().includes(s))),
    );
  }, [list.data, period.range, branch, type, search]);
  const active = rows.filter((r) => r.status !== "cancelled");

  async function openEdit(row: Row) {
    const [{ data: inv, error }, { data: lines }] = await Promise.all([
      db.from("sales_invoices").select("*").eq("id", row.id).single(),
      db.from("sales_invoice_lines").select("*").eq("invoice_id", row.id).order("created_at"),
    ]);
    if (error || !inv) return toast.error(errorMessage(error));
    setEditor({
      header: {
        id: inv.id,
        code: inv.code,
        date: inv.date,
        branch_id: inv.branch_id ?? "",
        customer_id: inv.customer_id,
        sale_type: inv.sale_type,
        delivery_date: inv.delivery_date ?? "",
        account_id: inv.account_id ?? "",
        discount: String(inv.discount ?? ""),
        paid: String(inv.paid ?? ""),
        status: inv.status,
        notes: inv.notes ?? "",
      },
      lines: (lines ?? []).map((l: Row) => ({ key: l.id, item_id: l.product_id, qty: String(l.qty), price: String(l.price) })),
    });
  }

  return (
    <div>
      <PageHeader
        title="فواتير البيع"
        subtitle="البيع الجاهز يُخصم من المخزون فوراً، وعربون الطلب يُخصم عند التسليم"
        actions={
          writable && (
            <Button variant="gold" onClick={() => setEditor({ header: emptyHeader(), lines: [newLine()] })}>
              <Plus /> فاتورة بيع جديدة
            </Button>
          )
        }
      />
      <StatGrid cols={4}>
        <StatCard label="عدد الفواتير" value={active.length} />
        <StatCard label="إجمالي المبيعات" tone="success" value={money(sum(active, (r) => r.total))} />
        <StatCard label="المحصّل" tone="info" value={money(sum(active, (r) => toNum(r.paid) + toNum(r.receipts_amount)))} />
        <StatCard label="المتبقي على العملاء" tone="danger" value={money(sum(active, (r) => r.remaining))} />
      </StatGrid>
      <Toolbar>
        <SearchBox value={search} onChange={setSearch} placeholder="بحث برقم الفاتورة أو العميل…" />
        <PeriodFilter state={period.state} onChange={period.setState} />
        <RefFilter table="branches" value={branch} onChange={setBranch} allLabel="كل الفروع" />
        <NativeSelect className="w-auto" value={type} onChange={setType} placeholder="كل أنواع البيع" options={SALE_TYPES} aria-label="نوع البيع" />
      </Toolbar>
      <DataList
        loading={list.isLoading}
        rows={rows}
        exportName="فواتير البيع"
        columns={[
          { key: "code", label: "الفاتورة", primary: true },
          { key: "date", label: "التاريخ", type: "date" },
          { key: "customer_name", label: "العميل" },
          { key: "sale_type", label: "النوع", render: (r) => SALE_TYPE_LABEL[r.sale_type], hideOnMobile: true },
          { key: "total", label: "الإجمالي", type: "money" },
          { key: "remaining", label: "المتبقي", type: "money", tone: (r) => (toNum(r.remaining) > 0 ? "danger" : "success") },
          { key: "status", label: "الحالة", render: (r) => <Badge tone={SALE_STATUS_TONE[r.status]}>{SALE_STATUS_LABEL[r.status]}</Badge>, csv: (r) => SALE_STATUS_LABEL[r.status] },
        ]}
        actions={(row) => (
          <>
            <Button variant="ghost" size="icon" className="size-8" onClick={() => setPrinting(row)} aria-label="طباعة">
              <Printer />
            </Button>
            {writable && (
              <Button variant="ghost" size="icon" className="size-8" onClick={() => openEdit(row)} aria-label="تعديل">
                <Pencil />
              </Button>
            )}
            {writable && canDelete && (
              <Button variant="ghost" size="icon" className="size-8 text-destructive" onClick={() => del.ask(row)} aria-label="حذف">
                <Trash2 />
              </Button>
            )}
          </>
        )}
      />
      {editor && <InvoiceEditor initial={editor} onClose={() => setEditor(null)} />}
      {printing && <InvoicePrint invoice={printing} onClose={() => setPrinting(null)} />}
      {del.dialog}
    </div>
  );
}

function InvoiceEditor({ initial, onClose }: { initial: { header: Header; lines: Line[] }; onClose: () => void }) {
  const [h, setH] = useState<Header>(initial.header);
  const [lines, setLines] = useState<Line[]>(initial.lines);
  const save = useRpc<{ p: Row }>("save_sales_invoice");
  const branchList = (useRows("branches", { order: "name", ascending: true }).data ?? []).filter((b) => b.active !== false);
  const branchStock = useRows("v_product_branch_stock", { order: "name", ascending: true }).data ?? [];
  const stockIn = (productId: string) =>
    toNum(branchStock.find((s) => s.product_id === productId && (s.branch_id ?? "") === (h.branch_id ?? ""))?.stock);
  const set = (k: keyof Header, v: string) => setH((x) => ({ ...x, [k]: v }));
  const subtotal = linesTotal(lines);
  const net = subtotal - toNum(h.discount);
  const remaining = net - toNum(h.paid);

  function submit() {
    if (branchList.length > 0 && !h.branch_id) return toast.error("اختر الفرع الذي تُباع منه البضاعة");
    if (!h.customer_id) return toast.error("اختر العميل");
    const valid = lines.filter((l) => l.item_id);
    if (valid.length === 0) return toast.error("أضف منتجاً واحداً على الأقل");
    if (valid.some((l) => toNum(l.qty) <= 0)) return toast.error("الكمية يجب أن تكون أكبر من صفر");
    if (toNum(h.discount) > subtotal) return toast.error("الخصم أكبر من إجمالي الفاتورة");
    if (toNum(h.paid) > net) return toast.error("المبلغ الواصل أكبر من صافي الفاتورة");
    if (toNum(h.paid) > 0 && !h.account_id) return toast.error("اختر الصندوق الذي استُلم فيه المبلغ الواصل");
    save.mutate(
      {
        p: {
          ...h,
          account_id: toNum(h.paid) > 0 ? h.account_id : "",
          lines: valid.map((l) => ({ product_id: l.item_id, qty: toNum(l.qty), price: toNum(l.price) })),
        },
      },
      {
        onSuccess: () => {
          toast.success(h.id ? "تم حفظ تعديلات الفاتورة" : "تم حفظ الفاتورة");
          onClose();
        },
        onError: (e) => toast.error(errorMessage(e)),
      },
    );
  }

  return (
    <Dialog open onOpenChange={(o) => !o && onClose()}>
      <DialogContent dir="rtl" className="max-h-[95vh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle className="text-right">{h.id ? `تعديل الفاتورة ${h.code}` : "فاتورة بيع جديدة"}</DialogTitle>
        </DialogHeader>
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
          <F label="التاريخ" required>
            <Input type="date" className="h-10" value={h.date} onChange={(e) => set("date", e.target.value)} />
          </F>
          <F label="نوع البيع" required>
            <NativeSelect value={h.sale_type} onChange={(v) => set("sale_type", v)} options={SALE_TYPES} />
          </F>
          <F label="الفرع (المخزن)" required={branchList.length > 0}>
            <RefSelect table="branches" select="id,name,active" filter={(r) => r.active !== false} value={h.branch_id} onChange={(v) => set("branch_id", v)} />
          </F>
          <F label="العميل" required className="sm:col-span-2" extra={<QuickAddButton kind="customers" onCreated={(r) => set("customer_id", r.id)} />}>
            <RefSelect
              table="v_customer_balances"
              select="id,name,balance,active"
              format={(r) => `${r.name} — رصيده ${money(r.balance)}`}
              filter={(r) => r.active !== false}
              value={h.customer_id}
              onChange={(v) => set("customer_id", v)}
            />
          </F>
          {h.sale_type !== "ready" && (
            <F label="موعد التسليم">
              <Input type="date" className="h-10" value={h.delivery_date} onChange={(e) => set("delivery_date", e.target.value)} />
            </F>
          )}
          {h.id && (
            <F label="حالة الفاتورة">
              <NativeSelect value={h.status} onChange={(v) => set("status", v)} options={SALE_STATUSES} />
            </F>
          )}
        </div>

        <div className="mt-2">
          <Label className="mb-2 block text-sm font-bold">المنتجات</Label>
          <LineItems
            lines={lines}
            onChange={setLines}
            table="v_product_stock"
            select="id,name,stock,sale_price,unit,active,kind"
            itemLabel="منتج"
            filter={isSellable}
            format={(r) => `${r.name} — متاح ${qty(h.branch_id ? stockIn(r.id) : r.stock)}${h.branch_id ? " بالفرع" : ""} — ${money(r.sale_price)}`}
            defaultPrice={(r) => toNum(r.sale_price)}
          />
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          <div className="space-y-3">
            <div className="grid grid-cols-2 gap-3">
              <F label="الخصم">
                <Input type="number" inputMode="decimal" min={0} step="any" className="h-10" value={h.discount} onChange={(e) => set("discount", e.target.value)} />
              </F>
              <F label={h.sale_type === "ready" ? "المبلغ الواصل" : "العربون الواصل"}>
                <Input type="number" inputMode="decimal" min={0} step="any" className="h-10" value={h.paid} onChange={(e) => set("paid", e.target.value)} />
              </F>
            </div>
            {toNum(h.paid) > 0 && (
              <F label="استُلم في (الصندوق / الحافظة)" required>
                <RefSelect table="v_account_balances" select="id,name,balance,active" format={accountLabel} filter={(r) => r.active !== false} value={h.account_id} onChange={(v) => set("account_id", v)} />
              </F>
            )}
            <F label="البيان">
              <Textarea rows={2} value={h.notes} onChange={(e) => set("notes", e.target.value)} />
            </F>
          </div>
          <TotalsBox
            rows={[
              { label: "الإجمالي", value: subtotal },
              { label: "الخصم", value: toNum(h.discount) },
              { label: "الصافي", value: net, strong: true },
              { label: "الواصل", value: toNum(h.paid), tone: "success" },
              { label: "المتبقي على العميل", value: remaining, tone: remaining > 0 ? "danger" : "success", strong: true },
            ]}
          />
        </div>
        <DialogFooter className="gap-2 sm:justify-start">
          <Button onClick={submit} disabled={save.isPending}>
            {save.isPending ? "جارٍ الحفظ…" : "حفظ الفاتورة"}
          </Button>
          <Button variant="outline" onClick={onClose}>
            إلغاء
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

function F({ label, required, children, className, extra }: { label: string; required?: boolean; children: React.ReactNode; className?: string; extra?: React.ReactNode }) {
  return (
    <div className={`space-y-1.5 ${className ?? ""}`}>
      <div className="flex items-center justify-between gap-2">
        <Label className="text-sm font-semibold">
          {label}
          {required && <span className="text-destructive"> *</span>}
        </Label>
        {extra}
      </div>
      {children}
    </div>
  );
}

function InvoicePrint({ invoice, onClose }: { invoice: Row; onClose: () => void }) {
  const settings = useSettings();
  const lines = useRows("v_sales_invoice_lines", { eq: { invoice_id: invoice.id }, order: "created_at", ascending: true }).data ?? [];
  return (
    <Dialog open onOpenChange={(o) => !o && onClose()}>
      <DialogContent dir="rtl" className="max-h-[95vh] overflow-y-auto sm:max-w-2xl">
        <div className="print-area" dir="rtl">
          <div className="flex items-start justify-between border-b pb-3">
            <div>
              <ProgramLogo image={settings.logo_data} name={settings.company_name} />
              <h2 className="text-xl font-extrabold">{settings.company_name}</h2>
              <p className="text-xs text-muted-foreground">{[settings.address, settings.phone].filter(Boolean).join(" — ")}</p>
            </div>
            <div className="text-left">
              <div className="text-lg font-bold">فاتورة بيع</div>
              <div className="num text-sm">{invoice.code}</div>
              <div className="text-xs text-muted-foreground">{fmtDate(invoice.date)}</div>
            </div>
          </div>
          <div className="my-3 grid grid-cols-2 gap-2 text-sm">
            <div>
              العميل: <b>{invoice.customer_name}</b>
            </div>
            <div>
              النوع: <b>{SALE_TYPE_LABEL[invoice.sale_type]}</b>
            </div>
            {invoice.customer_phone && <div>الهاتف: <span className="num">{invoice.customer_phone}</span></div>}
            {invoice.delivery_date && <div>موعد التسليم: {fmtDate(invoice.delivery_date)}</div>}
          </div>
          <table className="w-full border text-sm">
            <thead className="bg-secondary">
              <tr>
                <th className="border p-2 text-right">#</th>
                <th className="border p-2 text-right">المنتج</th>
                <th className="border p-2 text-right">الكمية</th>
                <th className="border p-2 text-right">السعر</th>
                <th className="border p-2 text-right">الإجمالي</th>
              </tr>
            </thead>
            <tbody>
              {lines.map((l, i) => (
                <tr key={l.id}>
                  <td className="border p-2">{i + 1}</td>
                  <td className="border p-2">{l.product_name}</td>
                  <td className="num border p-2">{qty(l.qty)}</td>
                  <td className="num border p-2">{money(l.price)}</td>
                  <td className="num border p-2">{money(l.line_total)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          <div className="mr-auto mt-3 w-full max-w-xs">
            <TotalsBox
              rows={[
                { label: "الإجمالي", value: toNum(invoice.subtotal) },
                { label: "الخصم", value: toNum(invoice.discount) },
                { label: "الصافي", value: toNum(invoice.total), strong: true },
                { label: "المدفوع", value: toNum(invoice.paid) + toNum(invoice.receipts_amount) },
                { label: "المتبقي", value: toNum(invoice.remaining), strong: true },
              ]}
            />
          </div>
          <p className="mt-3 text-xs text-muted-foreground">العملة: {settings.currency}</p>
          {invoice.notes && <p className="mt-2 text-sm">البيان: {invoice.notes}</p>}
          {settings.invoice_note && <p className="mt-4 border-t pt-2 text-center text-xs text-muted-foreground">{settings.invoice_note}</p>}
        </div>
        <DialogFooter className="no-print gap-2 sm:justify-start">
          <Button onClick={() => window.print()}>
            <Printer /> طباعة
          </Button>
          <Button variant="outline" onClick={onClose}>
            إغلاق
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
