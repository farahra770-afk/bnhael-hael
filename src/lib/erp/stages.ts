import { STAGES } from "./labels";

export const STAGE_NAMES = STAGES.map((s) => s.value);

/** Next manufacturing stage, or null when the order is at the last stage. */
export function nextStage(current: string | null | undefined): string | null {
  if (!current) return STAGE_NAMES[0] ?? null;
  const i = STAGE_NAMES.indexOf(current);
  return i >= 0 && i < STAGE_NAMES.length - 1 ? STAGE_NAMES[i + 1]! : null;
}

export function prevStage(current: string | null | undefined): string | null {
  const i = current ? STAGE_NAMES.indexOf(current) : -1;
  return i > 0 ? STAGE_NAMES[i - 1]! : null;
}

/** Stage path for an order: semi-finished parts end after carpentry; assembly orders start at assembly. */
export function orderStages(path: string | null | undefined, kind: string | null | undefined): string[] {
  if (kind === "semi") return STAGE_NAMES.slice(0, 1);
  if (path === "assembly") return STAGE_NAMES.slice(STAGE_NAMES.indexOf("التجميع"));
  return STAGE_NAMES;
}

export function nextOrderStage(current: string | null | undefined, path: string | null | undefined, kind: string | null | undefined): string | null {
  const list = orderStages(path, kind);
  if (!current) return list[0] ?? null;
  const i = list.indexOf(current);
  return i >= 0 && i < list.length - 1 ? list[i + 1]! : null;
}

export function prevOrderStage(current: string | null | undefined, path: string | null | undefined, kind: string | null | undefined): string | null {
  const list = orderStages(path, kind);
  const i = current ? list.indexOf(current) : -1;
  return i > 0 ? list[i - 1]! : null;
}
