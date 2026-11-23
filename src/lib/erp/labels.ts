import type { Row } from "./db";
import { money } from "./format";

export const SALE_TYPES = [
  { value: "ready", label: "بيع جاهز" },
  { value: "ready_deposit", label: "عربون جاهز" },
  { value: "order_deposit", label: "عربون طلب (تصنيع)" },
];
export const SALE_TYPE_LABEL: Record<string, string> = Object.fromEntries(SALE_TYPES.map((x) => [x.value, x.label]));

export const SALE_STATUSES = [
  { value: "pending", label: "قيد التنفيذ" },
  { value: "ready", label: "جاهزة للتسليم" },
  { value: "delivered", label: "تم التسليم" },
  { value: "cancelled", label: "ملغاة" },
];
export const SALE_STATUS_LABEL: Record<string, string> = Object.fromEntries(SALE_STATUSES.map((x) => [x.value, x.label]));
export const SALE_STATUS_TONE: Record<string, "warning" | "info" | "success" | "danger"> = {
  pending: "warning",
  ready: "info",
  delivered: "success",
  cancelled: "danger",
};

export const PAYMENT_TYPES = [
  { value: "cash", label: "نقداً (كامل المبلغ)" },
  { value: "partial", label: "دفع جزئي" },
  { value: "credit", label: "آجل" },
];
export const PAYMENT_TYPE_LABEL: Record<string, string> = Object.fromEntries(PAYMENT_TYPES.map((x) => [x.value, x.label]));

export const ACCOUNT_KINDS = [
  { value: "cash", label: "صندوق نقدي" },
  { value: "wallet", label: "حافظة / محفظة" },
];
export const ACCOUNT_KIND_LABEL: Record<string, string> = Object.fromEntries(ACCOUNT_KINDS.map((x) => [x.value, x.label]));

export const PRODUCTION_STATUSES = [
  { value: "planned", label: "مخطط" },
  { value: "in_progress", label: "قيد التنفيذ" },
  { value: "completed", label: "مكتمل" },
  { value: "cancelled", label: "ملغى" },
];
export const PRODUCTION_STATUS_LABEL: Record<string, string> = Object.fromEntries(PRODUCTION_STATUSES.map((x) => [x.value, x.label]));
export const PRODUCTION_STATUS_TONE: Record<string, "warning" | "info" | "success" | "danger" | "default"> = {
  planned: "default",
  in_progress: "warning",
  completed: "success",
  cancelled: "danger",
};

export const STAGES = ["النجارة", "التجميع", "الصنفرة", "الدهان", "التشطيب"].map((s) => ({ value: s, label: s }));

export const PRODUCT_KINDS = [
  { value: "finished", label: "منتج تام" },
  { value: "semi", label: "نصف مصنع" },
];

// Balance is hidden (null) for roles without finance access.
export const accountLabel = (r: Row) =>
  r.balance === null || r.balance === undefined ? String(r.name ?? "") : `${r.name} — رصيد ${money(r.balance)}`;
