import { createFileRoute } from "@tanstack/react-router";
import { useState } from "react";
import { CheckCircle2 } from "lucide-react";
import { toast } from "sonner";
import { CrudPage } from "@/components/erp/CrudPage";
import { Badge, NativeSelect, StatCard, StatGrid } from "@/components/erp/kit";
import { Button } from "@/components/ui/button";
import { errorMessage, useLookup, useRows, useSaveRow } from "@/lib/erp/db";
import { branchField, dateField, notesField } from "@/lib/erp/fields";
import { PRODUCTION_STATUSES, PRODUCTION_STATUS_LABEL, PRODUCTION_STATUS_TONE, STAGES } from "@/lib/erp/labels";
import { money, qty, sum, toNum } from "@/lib/erp/format";
import { useMe } from "@/hooks/use-me";
import { PRODUCTION_PATHS, assemblyRequirements, isProductionTarget } from "@/lib/erp/production";

export const Route = createFileRoute("/_authenticated/production/orders")({
  head: () => ({
    meta: [
      { title: "أوامر الإنتاج — المحاسب الذكي" },
      { name: "description", content: "أوامر الإنتاج ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:title", content: "أوامر الإنتاج — المحاسب الذكي" },
      { property: "og:description", content: "أوامر الإنتاج ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Orders,
});

function Orders() {
  const products = useLookup("products");
  const costs = useRows("v_product_costs", { order: "code" }).data ?? [];
  const costMap = new Map(costs.map((c) => [c.id, toNum(c.unit_cost)]));
  const assemblyCosts = useRows("v_product_assembly_costs", { order: "code" }).data ?? [];
  const assemblyCostMap = new Map(assemblyCosts.map((c) => [c.id, toNum(c.unit_cost)]));
  const components = useRows("assembly_lines", { order: "created_at" }).data ?? [];
  const stock = useRows("v_product_branch_stock", { order: "name" }).data ?? [];
  const costOf = (r: Record<string, any>) => (r.production_path === "assembly" ? assemblyCostMap : costMap).get(r.product_id) ?? 0;
  const [status, setStatus] = useState("");
  const save = useSaveRow("production_orders");
  const { can } = useMe();

  return (
    <CrudPage
      title="أوامر الإنتاج"
      subtitle=""
      table="production_orders"
      module="production"
      newLabel="أمر إنتاج جديد"
      order="date"
      dateKey="date"
      branchFilter
      searchKeys={["code", "notes", "stage"]}
      filterRows={(rows) => (status ? rows.filter((r) => r.status === status) : rows)}
      toolbarExtra={<NativeSelect className="w-auto" value={status} onChange={setStatus} placeholder="كل الحالات" options={PRODUCTION_STATUSES} aria-label="الحالة" />}
      stats={(rows) => (
        <StatGrid cols={4}>
          <StatCard label="أوامر قيد التنفيذ" tone="warning" value={rows.filter((r) => r.status === "in_progress" || r.status === "planned").length} />
          <StatCard label="أوامر مكتملة" tone="success" value={rows.filter((r) => r.status === "completed").length} />
          <StatCard label="كمية مكتملة" value={qty(sum(rows.filter((r) => r.status === "completed"), (r) => r.qty))} />
          <StatCard label="التكلفة التقديرية" tone="gold" value={money(sum(rows.filter((r) => r.status !== "cancelled"), (r) => toNum(r.qty) * costOf(r)))} />
        </StatGrid>
      )}
      rowActions={(row) =>
        can("production") && row.status !== "completed" && row.status !== "cancelled" ? (
          <Button
            variant="ghost"
            size="icon"
            className="size-8 text-success"
            title="اعتماد كمكتمل"
            aria-label="اعتماد كمكتمل"
            onClick={() =>
              save.mutate(
                { id: row.id, status: "completed" },
                { onSuccess: () => toast.success(row.production_path === "assembly" ? "تم التجميع: خُصمت القطع وأُضيف المنتج التام للمخزن" : "تم التصنيع: خُصمت المواد وأُضيف الإنتاج للمخزن"), onError: (e) => toast.error(errorMessage(e)) },
              )
            }
          >
            <CheckCircle2 />
          </Button>
        ) : null
      }
      fields={[
        dateField(),
        { name: "production_path", label: "مسار الإنتاج", type: "select", options: PRODUCTION_PATHS, required: true, default: "direct" },
        { name: "product_id", label: "المنتج", type: "ref", ref: "products", refSelect: "id,name,active,kind", refFilter: (r, v) => isProductionTarget(r, v.production_path), required: true },
        { name: "qty", label: "الكمية", type: "number", required: true, min: 0.001 },
        { name: "due_date", label: "موعد الإنجاز", type: "date" },
        { name: "status", label: "الحالة", type: "select", options: PRODUCTION_STATUSES, required: true, default: "planned" },
        { name: "stage", label: "المرحلة الحالية", type: "select", options: STAGES },
        { ...branchField(true), label: "فرع الاستلام", help: "عند اكتمال الأمر تُضاف الكمية إلى مخزون هذا الفرع" },
        { ...branchField(), name: "source_branch_id", label: "مخزن القطع النصف مصنعة", show: (v) => v.production_path === "assembly", help: "بدون فرع = المخزن العام" },
        notesField(),
      ]}
      onFieldChange={(name, _value, values) => name === "production_path" ? { ...values, product_id: "", stage: values.production_path === "assembly" ? "التجميع" : "", source_branch_id: "" } : values}
      formExtra={(v) =>
        v.product_id ? (
          <div className="mt-3 space-y-3 text-sm">
            <p>التكلفة التقديرية للأمر: <b className="num">{money(toNum(v.qty) * costOf(v))}</b></p>
            {v.production_path === "assembly" && <div className="overflow-x-auto">
              <table className="w-full text-right"><thead><tr className="border-b"><th className="py-2">القطعة</th><th>المطلوب</th><th>المتاح بالمخزن</th></tr></thead><tbody>
                {assemblyRequirements(components.filter((c) => c.product_id === v.product_id), v.qty, stock, v.source_branch_id ?? "").map((c) => <tr key={c.component_id} className="border-b"><td className="py-2">{products.get(c.component_id)}</td><td className="num">{qty(c.required)}</td><td className={c.required > c.available ? "num text-destructive" : "num text-success"}>{qty(c.available)}</td></tr>)}
              </tbody></table>
              {!components.some((c) => c.product_id === v.product_id) && <p role="alert" className="py-2 text-destructive">عرّف قطع التجميع في مكونات المنتج أولاً</p>}
            </div>}
          </div>
        ) : null
      }
      columns={[
        { key: "code", label: "الأمر", primary: true },
        { key: "date", label: "التاريخ", type: "date" },
        { key: "product_id", label: "المنتج", ref: products },
        { key: "production_path", label: "المسار", render: (r) => r.production_path === "assembly" ? "تجميع" : "تصنيع مباشر" },
        { key: "qty", label: "الكمية", type: "qty" },
        { key: "due_date", label: "موعد الإنجاز", type: "date", hideOnMobile: true },
        { key: "stage", label: "المرحلة", hideOnMobile: true },
        {
          key: "status",
          label: "الحالة",
          render: (r) => <Badge tone={PRODUCTION_STATUS_TONE[r.status]}>{PRODUCTION_STATUS_LABEL[r.status]}</Badge>,
          csv: (r) => PRODUCTION_STATUS_LABEL[r.status],
        },
      ]}
    />
  );
}
