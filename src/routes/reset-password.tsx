import { useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { toast } from "sonner";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { PasswordInput } from "@/components/ui/password-input";
import { Label } from "@/components/ui/label";

export const Route = createFileRoute("/reset-password")({
  head: () => ({
    meta: [
      { title: "تعيين كلمة مرور جديدة — المحاسب الذكي" },
      { name: "description", content: "عيّن كلمة مرور جديدة لحسابك في المحاسب الذكي." },
      { property: "og:title", content: "تعيين كلمة مرور جديدة — المحاسب الذكي" },
      { property: "og:description", content: "عيّن كلمة مرور جديدة لحسابك في المحاسب الذكي." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary" },
    ],
  }),
  component: ResetPassword,
});

function ResetPassword() {
  const navigate = useNavigate();
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    const { error } = await supabase.auth.updateUser({ password });
    setBusy(false);
    if (error) return toast.error(error.message);
    toast.success("تم تغيير كلمة المرور");
    navigate({ to: "/dashboard", replace: true });
  }

  return (
    <div dir="rtl" className="flex min-h-screen items-center justify-center bg-background p-5">
      <form onSubmit={submit} className="w-full max-w-sm space-y-4 rounded-2xl border bg-card p-6 shadow-[var(--shadow-card)]">
        <h1 className="text-xl font-bold">تعيين كلمة مرور جديدة</h1>
        <div className="space-y-1.5">
          <Label htmlFor="pw">كلمة المرور الجديدة</Label>
          <PasswordInput id="pw" dir="ltr" minLength={6} required value={password} onChange={(e) => setPassword(e.target.value)} className="h-11" />
        </div>
        <Button type="submit" className="h-11 w-full" disabled={busy}>
          {busy ? "انتظر…" : "حفظ كلمة المرور"}
        </Button>
      </form>
    </div>
  );
}
