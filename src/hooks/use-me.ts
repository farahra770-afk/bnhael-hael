import { useQuery } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { isNetworkError } from "@/lib/erp/outbox";
import { effectiveDelete, effectiveRead, effectiveSeePage, effectiveWrite, isAdmin, type AppRole, type Grant, type Module } from "@/lib/erp/permissions";

/** Pages the administrator hid from this user (finer control on top of the role). */
export function isBlocked(blocked: string[], path: string): boolean {
  const p = path.length > 1 ? path.replace(/\/+$/, "") : path;
  return p !== "/dashboard" && blocked.includes(p);
}

export type Me = {
  id: string;
  email: string;
  fullName: string;
  roles: AppRole[];
  blockedPages: string[];
  grants: Grant[];
};

export function useMe() {
  const q = useQuery({
    queryKey: ["me"],
    queryFn: async (): Promise<Me | null> => {
      const { data, error } = await supabase.auth.getUser();
      // Offline: throw so the last saved profile/permissions stay in use instead of "signed out".
      if (error && isNetworkError(error)) throw error;
      const user = data.user;
      if (!user) return null;
      const [{ data: roles, error: rolesErr }, { data: profile, error: profileErr }] = await Promise.all([
        supabase.from("user_roles").select("role").eq("user_id", user.id),
        supabase.from("profiles").select("full_name").eq("id", user.id).maybeSingle(),
      ]);
      const [{ data: blocks }, { data: grants }] = await Promise.all([
        supabase.from("user_page_blocks").select("path").eq("user_id", user.id),
        supabase.from("user_module_grants").select("module,can_read,can_write,can_delete").eq("user_id", user.id),
      ]);
      if (isNetworkError(rolesErr) || isNetworkError(profileErr)) throw rolesErr ?? profileErr;
      return {
        id: user.id,
        email: user.email ?? "",
        fullName: profile?.full_name || user.email?.split("@")[0] || "مستخدم",
        roles: (roles ?? []).map((r) => r.role as AppRole),
        blockedPages: (blocks ?? []).map((b) => b.path),
        grants: (grants ?? []) as Grant[],
      };
    },
    staleTime: 60_000,
  });
  const roles = q.data?.roles ?? [];
  const grants = q.data?.grants ?? [];
  return {
    ...q,
    me: q.data ?? null,
    roles,
    can: (m: Module) => effectiveWrite(roles, grants, m),
    canRead: (m: Module) => effectiveRead(roles, grants, m),
    canSee: (path: string) => effectiveSeePage(roles, grants, path) && !isBlocked(q.data?.blockedPages ?? [], path),
    /** Delete in a section: admin/general manager, or an employee granted delete there. */
    canDeleteIn: (m: Module) => effectiveDelete(roles, grants, m),
    /** Management-level delete (audit log, notifications). */
    canDelete: roles.includes("admin") || roles.includes("manager"),
    isAdmin: isAdmin(roles),
  };
}

export type Settings = {
  company_name: string;
  currency: string;
  phone: string | null;
  address: string | null;
  invoice_note: string | null;
  logo_data: string | null;
};

export function useSettings() {
  const q = useQuery({
    queryKey: ["rows", "settings-single"],
    queryFn: async (): Promise<Settings> => {
      const { data, error } = await supabase.from("settings").select("*").eq("id", 1).maybeSingle();
      if (error) throw error;
      return {
        company_name: data?.company_name ?? "المحاسب الذكي",
        currency: data?.currency ?? "ريال يمني",
        phone: data?.phone ?? null,
        address: data?.address ?? null,
        invoice_note: data?.invoice_note ?? null,
        logo_data: data?.logo_data ?? null,
      };
    },
    staleTime: 5 * 60_000,
  });
  return q.data ?? { company_name: "المحاسب الذكي", currency: "ريال يمني", phone: null, address: null, invoice_note: null, logo_data: null };
}
