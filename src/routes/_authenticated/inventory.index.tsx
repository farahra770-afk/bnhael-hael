import { createFileRoute, Link } from "@tanstack/react-router";
import { useMemo, useState } from "react";
import { ArrowLeftRight } from "lucide-react";
import { Badge, DataList, PageHeader, Panel, RefFilter, SearchBox, StatCard, StatGrid, Toolbar } from "@/components/erp/kit";
import { Button } from "@/components/ui/button";
import { useLookup, useRows, type Row } from "@/lib/erp/db";
import { money, qty, sum, toNum } from "@/lib/erp/format";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { QuickTransferDialog } from "@/components/erp/QuickTransferDialog";
import { BRANCH_KIND_LABEL } from "@/lib/erp/labels";
import { productStateLabel } from "@/lib/erp/inventory-ops";
import { useMe } from "@/hooks/use-me";

export const Route = createFileRoute("/_authenticated/inventory/")({
  head: () => ({
    meta: [
      { title: "مخازن الفروع — المحاسب الذكي" },
      { name: "description", content: "مخازن الفروع ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:title", content: "مخازن الفروع — المحاسب الذكي" },
      { property: "og:description", content: "مخازن الفروع ضمن نظام المحاسب الذكي لإدارة المصنع والحسابات." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Inventory,
});

function Inventory() {
  const branchStock = useRows("v_product_branch_stock", { order: "name", ascending: true });
  const totals = useRows("v_product_stock", { order: "name", ascending: true }).data ?? [];
  const costs = useRows("v_product_costs", { order: "code" }).data ?? [];
  const branchesList = useRows("branches", { order: "name", ascending: true }).data ?? [];
  const costMap = new Map(costs.map((c) => [c.id, toNum(c.unit_cost)]));
  const reservedMap = new Map(totals.map((t) => [t.id, toNum(t.reserved_qty)]));
  const cats = useLookup("product_categories");
  const [search, setSearch] = useState("");
  const [cat, setCat] = useState("");
  const [branch, setBranch] = useState("");
  const [kind, setKind] = useState("finished");
  const [transfer, setTransfer] = useState<Row | null>(null);
  const { can } = useMe();
  const kindMap = new Map(totals.map((p) => [p.id, p.kind]));
  const productMap = new Map(totals.map((p) => [p.id, p]));
  const stageStock = useRows("v_production_stage_stock", { order: "name", ascending: true }).data ?? [];
  const branchMap = new Map(branchesList.map((b) => [b.id, b]));

  const rows = useMemo(() => {
    const physical = (branchStock.data ?? []).map((r): Row => ({ ...r, quantity: r.stock, state: productStateLabel(productMap.get(r.product_id) ?? r) }));
    const ready = stageStock.filter((r) => toNum(r.ready_for_paint) > 0.0005).map((r): Row => ({
      ...r, quantity: r.ready_for_paint, stock: r.ready_for_paint, state: "جاهز للدهان (نصف مصنع)", branch_name: r.branch_name,
    }));
    return [...physical, ...ready]
      .filter((r) =>
        r.active !== false &&
        (kind === "ready" ? r.state.startsWith("جاهز للدهان") : kindMap.get(r.product_id) === kind && !r.state.startsWith("جاهز للدهان")) &&
        Math.abs(toNum(r.quantity)) > 0.0005 &&
        (!cat || r.category_id === cat) &&
        (!branch || r.branch_id === branch) &&
        (!search || String(r.name).includes(search) || String(r.code).includes(search)))
      .map((r): Row => ({
        ...r, id: `${r.state}-${r.product_id}-${r.branch_id ?? "none"}`,
        branch_label: `${r.branch_name ?? "المخزن العام (بدون فرع)"}${branchMap.get(r.branch_id)?.kind ? ` — ${BRANCH_KIND_LABEL[branchMap.get(r.branch_id)?.kind]}` : ""}`,
      }));
  }, [branchStock.data, stageStock, totals, kind, cat, branch, search]);

  const byBranch = [
    ...branchesList.filter((b) => kind !== "finished" || b.kind !== "other").map((b) => ({ id: b.id as string | null, name: `${b.name}${b.kind ? ` — ${BRANCH_KIND_LABEL[b.kind]}` : ""}` })),
    ...((branchStock.data ?? []).some((r) => !r.branch_id && Math.abs(toNum(r.stock)) > 0.0005) ? [{ id: null, name: "المخزن العام" }] : []),
  ].map((b) => {
    const rs = rows.filter((r) => (r.branch_id ?? null) === b.id && r.active !== false);
    return {
      id: b.id ?? "none",
      name: b.name,
      items: rs.filter((r) => toNum(r.stock) > 0).length,
      pieces: sum(rs, (r) => Math.max(0, toNum(r.quantity))),
      value: sum(rs, (r) => toNum(r.stock) * (costMap.get(r.product_id) ?? 0)),
    };
  });

  return (
    <div>
      <PageHeader
        title={kind === "semi" ? "مخزون أجزاء وقطع النجارة النصف مصنعة" : kind === "ready" ? "المخزون الوسيط — جاهز للدهان" : "مخازن المعرض والورشة — المنتجات التامة"}
        actions={
          <Button asChild variant="soft">
            <Link to="/inventory/transfers">
              <ArrowLeftRight /> تحويل بين الفروع
            </Link>
          </Button>
        }
      />
      <Tabs value={kind} onValueChange={setKind} className="mb-4">
        <TabsList className="h-auto flex-wrap"><TabsTrigger value="finished">المنتجات التامة الملوّنة</TabsTrigger><TabsTrigger value="ready">جاهز للدهان</TabsTrigger><TabsTrigger value="semi">أجزاء وقطع نصف مصنعة</TabsTrigger></TabsList>
      </Tabs>
      <StatGrid cols={4}>
        <StatCard label="قطع متاحة" tone="success" value={qty(sum(rows, (r) => Math.max(0, toNum(r.quantity))))} />
        <StatCard label="أصناف" value={new Set(rows.map((r) => r.product_id)).size} />
        <StatCard label="محجوزة لطلبيات" tone="warning" value={qty(sum(totals.filter((p) => kind !== "ready" && p.kind === kind), (r) => r.reserved_qty))} />
        <StatCard label="قيمة المخزون بالتكلفة" tone="gold" value={money(sum(rows, (r) => toNum(r.stock) * (costMap.get(r.product_id) ?? 0)))} />
      </StatGrid>

      {byBranch.length > 0 && (
        <div className="mb-4 grid grid-cols-2 gap-2.5 lg:grid-cols-4">
          {byBranch.map((b) => (
            <Button
              key={b.id}
              type="button"
              onClick={() => setBranch(b.id === "none" ? "" : branch === b.id ? "" : b.id)}
              variant="outline"
              className={`h-auto flex-col items-stretch rounded-lg p-3 text-right ${branch === b.id ? "ring-2 ring-ring" : ""}`}
            >
              <div className="font-bold">{b.name}</div>
              <div className="mt-1 text-xs text-muted-foreground">
                {b.items} صنف — <span className="num">{qty(b.pieces)}</span> قطعة
              </div>
              <div className="num mt-1 text-sm font-semibold text-accent-foreground">{money(b.value)}</div>
            </Button>
          ))}
        </div>
      )}

      <Toolbar>
        <SearchBox value={search} onChange={setSearch} />
        <RefFilter table="branches" value={branch} onChange={setBranch} allLabel="كل الفروع" />
        <RefFilter table="product_categories" value={cat} onChange={setCat} allLabel="كل التصنيفات" />
      </Toolbar>
      <Panel>
        <DataList
          loading={branchStock.isLoading}
          rows={rows}
          exportName={kind === "semi" ? "مخزون القطع النصف مصنعة" : kind === "ready" ? "المخزون الجاهز للدهان" : "مخزون المعرض والورشة"}
          empty={kind === "semi" ? "لا توجد قطع نصف مصنعة في المخازن" : kind === "ready" ? "لا يوجد رصيد جاهز للدهان" : "لا توجد منتجات تامة في المخازن"}
          actions={kind === "finished" && can("production") ? (r) => <Button variant="ghost" size="sm" onClick={() => setTransfer(r)}><ArrowLeftRight /> تحويل</Button> : undefined}
          columns={[
            { key: "name", label: "المنتج", primary: true },
            { key: "state", label: "نوع الرصيد", render: (r) => <Badge tone={r.state.startsWith("جاهز") ? "info" : r.kind === "semi" ? "warning" : "success"}>{r.state}</Badge>, csv: (r) => r.state },
            { key: "branch_label", label: "الموقع" },
            { key: "code", label: "الكود", hideOnMobile: true },
            { key: "category_id", label: "التصنيف", ref: cats, hideOnMobile: true },
            { key: "quantity", label: "المتاح", type: "qty", tone: (r) => (toNum(r.quantity) <= 0 ? "danger" : "success") },
            { key: "reserved", label: "محجوز (كل الفروع)", render: (r) => <span className="num">{qty(reservedMap.get(r.product_id))}</span>, hideOnMobile: true },
            { key: "sale_price", label: "السعر", type: "money" },
            {
              key: "availability",
              label: "الحالة",
              render: (r) => (toNum(r.quantity) <= 0 ? <Badge tone="danger">غير متوفر</Badge> : <Badge tone="success">متوفر</Badge>),
              hideOnMobile: true,
            },
          ]}
        />
      </Panel>
      <QuickTransferDialog row={transfer} branches={branchesList} onClose={() => setTransfer(null)} />
    </div>
  );
}
