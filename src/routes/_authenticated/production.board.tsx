import { createFileRoute, Link } from "@tanstack/react-router";
import { useState } from "react";
import { ArrowLeft, ArrowRight, CheckCircle2, Play } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { NativeSelect, PageHeader, Panel } from "@/components/erp/kit";
import { errorMessage, useLookup, useRows, useSaveRow, type Row } from "@/lib/erp/db";
import { STAGE_NAMES, nextOrderStage, prevOrderStage } from "@/lib/erp/stages";
import { fmtDate, qty } from "@/lib/erp/format";
import { useMe } from "@/hooks/use-me";

export const Route = createFileRoute("/_authenticated/production/board")({
  head: () => ({
    meta: [
      { title: "لوحة مراحل التصنيع — المحاسب الذكي" },
      { name: "description", content: "متابعة أوامر الإنتاج حسب مراحل خط التصنيع ونقلها بين المراحل بضغطة زر." },
      { property: "og:title", content: "لوحة مراحل التصنيع — المحاسب الذكي" },
      { property: "og:description", content: "متابعة أوامر الإنتاج حسب مراحل خط التصنيع ونقلها بين المراحل بضغطة زر." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Board,
});

const WAITING = "__waiting";

function Board() {
  const orders = useRows("production_orders", { order: "date" });
  const products = useLookup("products");
  const kinds = new Map((useRows("products", { order: "code" }).data ?? []).map((p) => [p.id, p.kind]));
  const branches = useLookup("branches");
  const save = useSaveRow("production_orders");
  const { can } = useMe();
  const canWrite = can("production");
  const [branch, setBranch] = useState("");
  const today = new Date().toISOString().slice(0, 10);

  const open = (orders.data ?? []).filter((o) => (o.status === "planned" || o.status === "in_progress") && (!branch || o.branch_id === branch));
  const columns = [
    { key: WAITING, label: "الانتظار" },
    ...STAGE_NAMES.map((s) => ({ key: s, label: s })),
  ];
  const colOf = (o: Row) => (o.status === "planned" || !o.stage || !STAGE_NAMES.includes(o.stage) ? WAITING : o.stage);

  function move(o: Row, values: Row, msg: string) {
    save.mutate({ id: o.id, ...values }, { onSuccess: () => toast.success(msg), onError: (e) => toast.error(errorMessage(e)) });
  }

  return (
    <div>
      <PageHeader
        title="لوحة مراحل التصنيع"
        subtitle="أين يقف كل أمر إنتاج الآن — انقل الأمر للمرحلة التالية بضغطة واحدة"
        actions={<NativeSelect className="w-auto" value={branch} onChange={setBranch} placeholder="كل الفروع" options={[...branches].map(([value, label]) => ({ value, label }))} aria-label="الفرع" />}
      />
      {orders.isLoading ? (
        <Panel><p className="py-6 text-center text-sm text-muted-foreground">جارٍ التحميل…</p></Panel>
      ) : (
        <div className="-mx-4 flex snap-x snap-mandatory gap-3 overflow-x-auto px-4 pb-4">
          {columns.map((c) => {
            const items = open.filter((o) => colOf(o) === c.key);
            return (
              <section key={c.key} className="w-[82vw] max-w-[300px] shrink-0 snap-start rounded-xl border bg-secondary/40 p-2 sm:w-72">
                <header className="mb-2 flex items-center justify-between px-1">
                  <h2 className="font-bold">{c.label}</h2>
                  <span className="rounded-full bg-card px-2 py-0.5 text-xs font-semibold">{items.length}</span>
                </header>
                <div className="space-y-2">
                  {items.length === 0 && <p className="py-4 text-center text-xs text-muted-foreground">لا توجد أوامر</p>}
                  {items.map((o) => {
                    const kind = kinds.get(o.product_id);
                    const next = nextOrderStage(c.key === WAITING ? null : o.stage, o.production_path, kind);
                    const prev = c.key === WAITING ? null : prevOrderStage(o.stage, o.production_path, kind);
                    const late = o.due_date && o.due_date < today;
                    return (
                      <article key={o.id} className="rounded-lg border bg-card p-3 shadow-[var(--shadow-card)]">
                        <div className="flex items-center justify-between gap-2">
                          <span className="text-xs font-semibold text-muted-foreground" dir="ltr">{o.code}</span>
                          {o.due_date && <span className={late ? "text-xs font-bold text-destructive" : "text-xs text-muted-foreground"}>{late ? "متأخر " : ""}{fmtDate(o.due_date)}</span>}
                        </div>
                        <div className="mt-1 font-bold">{products.get(o.product_id) ?? "—"}</div>
                        <div className="text-xs text-muted-foreground">{o.production_path === "assembly" ? "تجميع من قطع نصف مصنعة" : "تصنيع مباشر"}</div>
                        <div className="text-sm text-muted-foreground">الكمية: <b className="num text-foreground">{qty(o.qty)}</b>{o.branch_id ? ` · ${branches.get(o.branch_id) ?? ""}` : ""}</div>
                        {canWrite && (
                          <div className="mt-3 flex gap-1.5">
                            {prev && (
                              <Button size="icon" variant="outline" className="size-10 shrink-0" aria-label="إرجاع للمرحلة السابقة" disabled={save.isPending} onClick={() => move(o, { stage: prev }, `أُعيد الأمر إلى ${prev}`)}>
                                <ArrowRight />
                              </Button>
                            )}
                            {next ? (
                              <Button className="h-10 flex-1" disabled={save.isPending} onClick={() => move(o, { stage: next, status: "in_progress" }, `انتقل الأمر إلى ${next}`)}>
                                {c.key === WAITING ? <><Play /> بدء: {next}</> : <>{next} <ArrowLeft /></>}
                              </Button>
                            ) : (
                              <Button variant="gold" className="h-10 flex-1" disabled={save.isPending} onClick={() => move(o, { status: "completed" }, o.production_path === "assembly" ? "اكتمل التجميع: خُصمت القطع وأُضيف المنتج التام" : "اكتمل التصنيع: أُضيفت الكمية وخُصمت المواد")}>
                                <CheckCircle2 /> اعتماد الاكتمال
                              </Button>
                            )}
                          </div>
                        )}
                      </article>
                    );
                  })}
                </div>
              </section>
            );
          })}
        </div>
      )}
      <p className="text-xs text-muted-foreground">
        الأوامر المكتملة والملغاة تظهر في <Link to="/production/orders" className="text-info hover:underline">أوامر الإنتاج</Link>.
      </p>
    </div>
  );
}
