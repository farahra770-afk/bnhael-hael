// Mirrors public.can_write / public.can_read / public.can_delete in the database.
// The database is the real enforcement; this only hides menus, pages and buttons in the UI.
export type AppRole = "admin" | "manager" | "accountant" | "sales" | "purchases" | "storekeeper" | "viewer";
export type Module = "admin" | "sales" | "purchases" | "finance" | "production" | "workers";

export const ROLES: AppRole[] = ["admin", "manager", "accountant", "sales", "purchases", "storekeeper", "viewer"];

export const ROLE_LABELS: Record<AppRole, string> = {
  admin: "مدير النظام",
  manager: "مدير عام",
  accountant: "محاسب",
  sales: "مبيعات",
  purchases: "مشتريات",
  storekeeper: "أمين مخزن / إنتاج",
  viewer: "اطلاع فقط",
};

export const ROLE_HINTS: Record<AppRole, string> = {
  admin: "كل الشاشات والصلاحيات وإدارة المستخدمين",
  manager: "كل العمليات والحذف والإعدادات",
  accountant: "المبيعات والمشتريات والمالية والعمال والتقارير",
  sales: "فواتير البيع والعملاء وسندات القبض والطلبيات فقط",
  purchases: "المشتريات والموردون والمواد فقط",
  storekeeper: "الإنتاج والمواد ومخازن الفروع فقط",
  viewer: "عرض كل البيانات والتقارير بدون تعديل",
};

const MODULE_ACCESS: Record<AppRole, Module[]> = {
  admin: ["admin", "sales", "purchases", "finance", "production", "workers"],
  manager: ["admin", "sales", "purchases", "finance", "production", "workers"],
  accountant: ["sales", "purchases", "finance", "workers"],
  sales: ["sales"],
  purchases: ["purchases"],
  storekeeper: ["production", "purchases"],
  viewer: [],
};

// Which sections' data each role may read (mirror of public.can_read).
const READ_ACCESS: Record<AppRole, Module[]> = {
  admin: ["sales", "purchases", "finance", "production", "workers"],
  manager: ["sales", "purchases", "finance", "production", "workers"],
  accountant: ["sales", "purchases", "finance", "production", "workers"],
  viewer: ["sales", "purchases", "finance", "production", "workers"],
  sales: ["sales"],
  purchases: ["purchases"],
  storekeeper: ["production", "purchases"],
};

const SALES_PAGES = ["/sales/quick", "/sales/invoices", "/customers", "/customer-receipts", "/sales/orders", "/sales/radar", "/sales/appointments", "/sales/estimator", "/sales/used-items", "/sales/services", "/sales/custom-orders"];
const SALES_GROUP = [...SALES_PAGES, "/sales/returns", "/inventory", "/inventory/transfers", "/reports/sales", "/reports/customers"];
const PURCHASES_GROUP = [
  "/purchases/invoices",
  "/suppliers",
  "/supplier-payments",
  "/purchases/returns",
  "/materials",
  "/material-categories",
  "/units",
  "/reports/purchases",
  "/reports/suppliers",
];
const FINANCE_GROUP = ["/accounts", "/transfers", "/expenses", "/loans", "/loans/entries", "/expense-types", "/reports/cash", "/reports/expenses"];
const PRODUCTION_GROUP = [
  "/products",
  "/production/costing",
  "/product-categories",
  "/production/orders",
  "/production/board",
  "/production/consumption",
  "/materials/issues",
  "/reports/production",
];
const WORKERS_GROUP = ["/workers", "/workers/weekly", "/workers/piece-jobs", "/workers/drawings", "/workers/payments", "/reports/workers"];
const ADMIN_ONLY = ["/opening-balances", "/branches", "/users", "/audit-log", "/settings", "/reports/financial"];

// Pages each role can open. "all" = every page.
const PAGE_ACCESS: Record<AppRole, "all" | string[]> = {
  admin: "all",
  manager: "all",
  viewer: [...SALES_GROUP, ...PURCHASES_GROUP, ...FINANCE_GROUP, ...PRODUCTION_GROUP, ...WORKERS_GROUP],
  accountant: [...SALES_GROUP, ...PURCHASES_GROUP, ...FINANCE_GROUP, ...WORKERS_GROUP, "/reports/production"],
  sales: SALES_PAGES,
  purchases: PURCHASES_GROUP,
  storekeeper: [...PRODUCTION_GROUP, "/materials", "/material-categories", "/units", "/inventory", "/inventory/transfers"],
};

export function canWrite(roles: AppRole[], module: Module): boolean {
  return roles.some((r) => MODULE_ACCESS[r]?.includes(module));
}

export function canRead(roles: AppRole[], module: Module): boolean {
  if (module === "admin") return roles.includes("admin") || roles.includes("manager");
  return roles.some((r) => READ_ACCESS[r]?.includes(module));
}

export function canDelete(roles: AppRole[]): boolean {
  return roles.includes("admin") || roles.includes("manager");
}

export function isAdmin(roles: AppRole[]): boolean {
  return roles.includes("admin");
}

// Homepage privacy only: existing module permissions remain unchanged.
export function canSeeSensitiveDashboard(roles: AppRole[]): boolean {
  return roles.some((role) => role === "admin" || role === "manager");
}

/** Header bell (alerts + other users' activity): administration and accountants only. */
export function canSeeNotifications(roles: AppRole[]): boolean {
  return roles.some((role) => role === "admin" || role === "manager" || role === "accountant");
}

export function canSeePage(roles: AppRole[], path: string): boolean {
  const p = path.length > 1 ? path.replace(/\/+$/, "") : path;
  if (p === "/dashboard") return roles.length > 0;
  return roles.some((r) => {
    const a = PAGE_ACCESS[r];
    if (!a) return false;
    return a === "all" || a.includes(p);
  });
}

export const ADMIN_PAGES = ADMIN_ONLY;

// ---- Per-employee overrides (mirror of public.user_module_grants) ----
export type BusinessModule = Exclude<Module, "admin">;
export const BUSINESS_MODULES: BusinessModule[] = ["sales", "purchases", "finance", "production", "workers"];
export const MODULE_LABELS: Record<BusinessModule, string> = {
  sales: "المبيعات والعملاء",
  purchases: "المشتريات والموردون والمواد",
  finance: "الصناديق والمصروفات والسلف",
  production: "المنتجات والإنتاج",
  workers: "العمال والأجور",
};
export type Grant = { module: BusinessModule; can_read: boolean; can_write: boolean; can_delete: boolean };

const MODULE_PAGES: Record<BusinessModule, string[]> = {
  sales: SALES_GROUP,
  purchases: PURCHASES_GROUP,
  finance: FINANCE_GROUP,
  production: [...PRODUCTION_GROUP, "/inventory", "/inventory/transfers"],
  workers: WORKERS_GROUP,
};

const isTop = (roles: AppRole[]) => roles.includes("admin") || roles.includes("manager");
const grantFor = (grants: Grant[], m: Module) => grants.find((g) => g.module === m);

/** Role access, replaced per section by the administrator's override when one exists. */
export function effectiveRead(roles: AppRole[], grants: Grant[], m: Module): boolean {
  if (isTop(roles)) return true;
  const g = grantFor(grants, m);
  return g ? g.can_read || g.can_write : canRead(roles, m);
}
export function effectiveWrite(roles: AppRole[], grants: Grant[], m: Module): boolean {
  if (isTop(roles)) return true;
  const g = grantFor(grants, m);
  return g ? g.can_write : canWrite(roles, m);
}
export function effectiveDelete(roles: AppRole[], grants: Grant[], m: Module): boolean {
  if (canDelete(roles)) return true;
  return effectiveWrite(roles, grants, m) && !!grantFor(grants, m)?.can_delete;
}
export function effectiveSeePage(roles: AppRole[], grants: Grant[], path: string): boolean {
  const p = path.length > 1 ? path.replace(/\/+$/, "") : path;
  if (isTop(roles)) return canSeePage(roles, p);
  const mods = BUSINESS_MODULES.filter((m) => MODULE_PAGES[m].includes(p));
  if (mods.some((m) => grantFor(grants, m))) {
    return mods.some((m) => (grantFor(grants, m) ? effectiveRead(roles, grants, m) : canSeePage(roles, p)));
  }
  if (p === "/dashboard") return roles.length > 0 || grants.some((g) => g.can_read || g.can_write);
  return canSeePage(roles, p);
}
