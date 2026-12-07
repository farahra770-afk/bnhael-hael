CREATE TABLE public.user_module_grants (
  user_id uuid NOT NULL,
  module text NOT NULL CHECK (module IN ('sales','purchases','finance','production','workers')),
  can_read boolean NOT NULL DEFAULT false,
  can_write boolean NOT NULL DEFAULT false,
  can_delete boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, module)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_module_grants TO authenticated;
GRANT ALL ON public.user_module_grants TO service_role;
ALTER TABLE public.user_module_grants ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own or admin read grants" ON public.user_module_grants FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "admin insert grants" ON public.user_module_grants FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(), 'admin') AND user_id <> auth.uid());
CREATE POLICY "admin update grants" ON public.user_module_grants FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(), 'admin') AND user_id <> auth.uid())
  WITH CHECK (public.has_role(auth.uid(), 'admin') AND user_id <> auth.uid());
CREATE POLICY "admin delete grants" ON public.user_module_grants FOR DELETE TO authenticated
  USING (public.has_role(auth.uid(), 'admin'));

CREATE OR REPLACE FUNCTION public.can_read(_module text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
SELECT auth.uid() IS NOT NULL AND _module IN ('common','admin','sales','purchases','finance','production','workers') AND (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND (role IN ('admin','manager') OR _module = 'common'))
  OR CASE WHEN EXISTS (SELECT 1 FROM public.user_module_grants g WHERE g.user_id = auth.uid() AND g.module = _module)
    THEN EXISTS (SELECT 1 FROM public.user_module_grants g WHERE g.user_id = auth.uid() AND g.module = _module AND (g.can_read OR g.can_write))
    ELSE EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND (
      (role IN ('accountant','viewer') AND _module IN ('sales','purchases','finance','production','workers'))
      OR (role = 'sales' AND _module = 'sales') OR (role = 'purchases' AND _module = 'purchases')
      OR (role = 'storekeeper' AND _module IN ('production','purchases'))))
  END) $$;

CREATE OR REPLACE FUNCTION public.can_write(_module text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
SELECT auth.uid() IS NOT NULL AND _module IN ('admin','sales','purchases','finance','production','workers') AND (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role IN ('admin','manager'))
  OR CASE WHEN EXISTS (SELECT 1 FROM public.user_module_grants g WHERE g.user_id = auth.uid() AND g.module = _module)
    THEN EXISTS (SELECT 1 FROM public.user_module_grants g WHERE g.user_id = auth.uid() AND g.module = _module AND g.can_write)
    ELSE EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND (
      (role = 'accountant' AND _module IN ('sales','purchases','finance','workers'))
      OR (role = 'sales' AND _module = 'sales') OR (role = 'purchases' AND _module = 'purchases')
      OR (role = 'storekeeper' AND _module IN ('production','purchases'))))
  END) $$;

CREATE OR REPLACE FUNCTION public.can_delete_in(_module text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
SELECT public.can_delete() OR (public.can_write(_module) AND EXISTS (
  SELECT 1 FROM public.user_module_grants g WHERE g.user_id = auth.uid() AND g.module = _module AND g.can_delete)) $$;
REVOKE EXECUTE ON FUNCTION public.can_delete_in(text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.can_delete_in(text) TO authenticated, service_role;

DO $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT d.tablename, d.policyname, substring(i.with_check from 'can_write\(''(\w+)''') AS mod
    FROM pg_policies d JOIN pg_policies i ON i.schemaname = 'public' AND i.tablename = d.tablename AND i.cmd = 'INSERT'
    WHERE d.schemaname = 'public' AND d.cmd = 'DELETE' AND d.qual = 'can_delete()'
  LOOP
    IF r.mod IN ('sales','purchases','finance','production','workers') THEN
      EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, r.tablename);
      EXECUTE format('CREATE POLICY %I ON public.%I FOR DELETE TO authenticated USING (public.can_delete_in(%L))', r.policyname, r.tablename, r.mod);
    END IF;
  END LOOP;
END $$;