import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import type { SupabaseClient } from "@supabase/supabase-js";
import { supabase } from "@/integrations/supabase/client";
import { isOnline, reportNetworkFailure } from "./connectivity";
import { currentUserId } from "./offline-auth";
import { enqueue, isNetworkError, newId, pendingRowsFor, QUEUED, subscribeOutbox, loadOutbox, type OutboxOp } from "./outbox";
import { useSyncExternalStore } from "react";

// Untyped handle so generic screens can address any table/view by name.
export const db = supabase as unknown as SupabaseClient;

export type Row = Record<string, any>;

type PgError = { code?: string; message?: string; details?: string; hint?: string };

/** Turns database errors into clear Arabic messages for the user. */
export function errorMessage(e: unknown): string {
  const err = (e ?? {}) as PgError;
  const msg = err.message ?? String(e ?? "");
  if (/[\u0600-\u06FF]/.test(msg)) return msg; // our own validation messages are already Arabic
  switch (err.code) {
    case "23503":
      return "لا يمكن تنفيذ العملية لأن هذا السجل مرتبط بعمليات أخرى. احذف أو عدّل العمليات المرتبطة أولاً.";
    case "PT409":
      return "هذه العملية سُجّلت مسبقاً — لم تُقبل البيانات المكررة.";
    case "23505":
      return "هذه القيمة مسجّلة مسبقاً (مكررة).";
    case "23514":
      return "قيمة غير صحيحة: تأكد أن المبالغ والكميات موجبة وأن الخصم والمدفوع لا يتجاوزان الإجمالي.";
    case "23502":
      return "يوجد حقل مطلوب لم يُعبّأ.";
    case "42501":
      return "لا تملك صلاحية تنفيذ هذه العملية.";
    case "22P02":
      return "صيغة إحدى القيم غير صحيحة.";
  }
  if (/row-level security/i.test(msg)) return "لا تملك صلاحية تنفيذ هذه العملية.";
  if (/Failed to fetch|NetworkError/i.test(msg)) return "تعذّر الاتصال بالخادم. تحقق من الإنترنت ثم أعد المحاولة.";
  return msg || "حدث خطأ غير متوقع";
}

export type ListOptions = {
  select?: string;
  order?: string;
  ascending?: boolean;
  eq?: Record<string, unknown>;
  enabled?: boolean;
  /** Lists only: show this device's not-yet-synced inserts with a "pending sync" badge. */
  withPending?: boolean;
};

async function fetchAll(table: string, opts: ListOptions): Promise<Row[]> {
  const pageSize = 1000;
  const out: Row[] = [];
  for (let from = 0; from < 50000; from += pageSize) {
    let q = db.from(table).select(opts.select ?? "*");
    for (const [k, v] of Object.entries(opts.eq ?? {})) {
      if (v !== undefined && v !== null && v !== "") q = q.eq(k, v as string);
    }
    if (opts.order !== "") q = q.order(opts.order ?? "created_at", { ascending: opts.ascending ?? false });
    const { data, error } = await q.range(from, from + pageSize - 1);
    if (error) throw error;
    out.push(...((data as Row[]) ?? []));
    if (!data || data.length < pageSize) break;
  }
  return out;
}

export function rowsQueryKey(table: string, opts: ListOptions = {}) {
  return ["rows", table, opts.select ?? "*", opts.order ?? "created_at", opts.ascending ?? false, opts.eq ?? {}] as const;
}

let outboxSnap = "";
let outboxItems: ReturnType<typeof loadOutbox> = [];
function outboxSnapshot() {
  const raw = typeof window === "undefined" ? "" : (window.localStorage.getItem("erp-outbox-v1") ?? "");
  if (raw !== outboxSnap) { outboxSnap = raw; outboxItems = loadOutbox(); }
  return outboxItems;
}
const noItems: ReturnType<typeof loadOutbox> = [];

export function useRows<T extends Row = Row>(table: string, opts: ListOptions = {}) {
  const items = useSyncExternalStore(subscribeOutbox, outboxSnapshot, () => noItems);
  const { withPending: _wp, ...queryOpts } = opts;
  const q = useRowsQuery<T>(table, queryOpts);
  const pending = opts.withPending ? pendingRowsFor(table, items) : [];
  if (!pending.length || !q.data) return q;
  return { ...q, data: [...(pending as T[]), ...q.data] } as typeof q;
}

function useRowsQuery<T extends Row = Row>(table: string, opts: ListOptions) {
  return useQuery({
    queryKey: rowsQueryKey(table, opts),
    queryFn: () => fetchAll(table, opts) as Promise<T[]>,
    enabled: opts.enabled ?? true,
    staleTime: 15_000,
  });
}

/** id -> label lookup for reference columns. */
export function useLookup(table: string, label = "name") {
  const q = useRows(table, { select: `id,${label}`, order: label, ascending: true });
  const map = new Map<string, string>();
  for (const r of q.data ?? []) map.set(r.id, r[label]);
  return map;
}

/** Sends one save/delete/RPC to the backend. Also used to replay the offline outbox. */
export async function runOp(op: OutboxOp, key?: string): Promise<unknown> {
  const h = <B extends { setHeader(n: string, v: string): B }>(b: B) => (key ? b.setHeader("x-idempotency-key", key) : b);
  if (op.kind === "save") {
    const { id, ...rest } = op.values;
    if (id) {
      const { data, error } = await h(db.from(op.table).update(rest).eq("id", id as string).select()).single();
      if (error) throw error;
      return data as Row;
    }
    const { data, error } = await h(db.from(op.table).insert(rest).select()).single();
    if (error) throw error;
    return data as Row;
  }
  if (op.kind === "delete") {
    const { error, count } = await h(db.from(op.table).delete({ count: "exact" }).eq("id", op.id));
    if (error) throw error;
    if (count === 0) throw new Error("لم يُحذف السجل: لا تملك صلاحية الحذف أو أنه حُذف مسبقاً.");
    return undefined;
  }
  const { data, error } = await h(db.rpc(op.fn, op.args));
  if (error) throw error;
  return data;
}

/**
 * Online: send now. Offline: keep the operation on this device (survives closing
 * the app) and replay it automatically when the connection returns.
 */
async function sendOrQueue(op: OutboxOp): Promise<unknown> {
  // One key per save: the server rejects a second write with the same key, so a
  // retry or offline replay can never duplicate it.
  const key = newId();
  if (isOnline()) {
    try {
      return await runOp(op, key);
    } catch (e) {
      if (!isNetworkError(e)) throw e;
      reportNetworkFailure();
      // Connection dropped mid-request: queue with the same key, so if the server
      // already applied it the replay is recognised and dropped.
    }
  }
  const userId = await currentUserId();
  if (!userId) throw new Error("انتهت جلسة الدخول على هذا الجهاز. اتصل بالإنترنت وسجّل الدخول ثم أعد المحاولة.");
  try {
    enqueue(userId, op, key);
  } catch {
    throw new Error("تعذّر حفظ العملية على الجهاز لأن مساحة التخزين ممتلئة. اتصل بالإنترنت ثم أعد المحاولة.");
  }
  // Saved silently on the device; it syncs automatically when the connection returns.
  return QUEUED;
}

export function useSaveRow(table: string) {
  const qc = useQueryClient();
  return useMutation({
    networkMode: "always",
    mutationFn: async (values: Row) => (await sendOrQueue({ kind: "save", table, values })) as Row,
    onSuccess: () => qc.invalidateQueries(),
  });
}

export function useDeleteRow(table: string) {
  const qc = useQueryClient();
  return useMutation({
    networkMode: "always",
    mutationFn: async (id: string) => {
      await sendOrQueue({ kind: "delete", table, id });
    },
    onSuccess: () => qc.invalidateQueries(),
  });
}

export function useRpc<TArgs extends Row>(fn: string) {
  const qc = useQueryClient();
  return useMutation({
    networkMode: "always",
    mutationFn: async (args: TArgs) => sendOrQueue({ kind: "rpc", fn, args }),
    onSuccess: () => qc.invalidateQueries(),
  });
}

/** Strip empty strings to null so optional foreign keys/dates are valid. */
export function cleanValues(values: Row): Row {
  const out: Row = {};
  for (const [k, v] of Object.entries(values)) out[k] = v === "" ? null : v;
  return out;
}
