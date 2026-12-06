CREATE OR REPLACE FUNCTION public.download_business_backup()
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public
AS $function$
DECLARE tables jsonb;
BEGIN
  IF auth.uid() IS NULL OR NOT public.can_delete() THEN
    RAISE EXCEPTION 'النسخ الاحتياطية متاحة لمدير النظام والمدير العام فقط' USING ERRCODE = '42501';
  END IF;
  SELECT jsonb_object_agg(name, rows) INTO tables FROM (
    SELECT 'customer_appointments' AS name, coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) AS rows FROM public.customer_appointments x
    UNION ALL SELECT 'accounts', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.accounts x
    UNION ALL SELECT 'audit_log', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.audit_log x
    UNION ALL SELECT 'bom_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.bom_lines x
    UNION ALL SELECT 'assembly_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.assembly_lines x
    UNION ALL SELECT 'assembly_consumption', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.assembly_consumption x
    UNION ALL SELECT 'branches', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.branches x
    UNION ALL SELECT 'code_counters', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.code_counters x
    UNION ALL SELECT 'customer_receipts', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.customer_receipts x
    UNION ALL SELECT 'customers', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.customers x
    UNION ALL SELECT 'expense_types', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.expense_types x
    UNION ALL SELECT 'expenses', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.expenses x
    UNION ALL SELECT 'material_categories', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.material_categories x
    UNION ALL SELECT 'materials', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.materials x
    UNION ALL SELECT 'material_issues', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.material_issues x
    UNION ALL SELECT 'product_categories', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.product_categories x
    UNION ALL SELECT 'product_options', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.product_options x
    UNION ALL SELECT 'product_opening_stock', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.product_opening_stock x
    UNION ALL SELECT 'product_transfers', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.product_transfers x
    UNION ALL SELECT 'production_consumption', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.production_consumption x
    UNION ALL SELECT 'production_orders', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.production_orders x
    UNION ALL SELECT 'products', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.products x
    UNION ALL SELECT 'profiles', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.profiles x
    UNION ALL SELECT 'purchase_invoice_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.purchase_invoice_lines x
    UNION ALL SELECT 'purchase_invoices', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.purchase_invoices x
    UNION ALL SELECT 'purchase_returns', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.purchase_returns x
    UNION ALL SELECT 'sales_invoice_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.sales_invoice_lines x
    UNION ALL SELECT 'sales_invoices', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.sales_invoices x
    UNION ALL SELECT 'sales_returns', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.sales_returns x
    UNION ALL SELECT 'settings', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.settings x
    UNION ALL SELECT 'supplier_payments', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.supplier_payments x
    UNION ALL SELECT 'suppliers', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.suppliers x
    UNION ALL SELECT 'transfers', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.transfers x
    UNION ALL SELECT 'units', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.units x
    UNION ALL SELECT 'user_roles', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.user_roles x
    UNION ALL SELECT 'user_page_blocks', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.user_page_blocks x
    UNION ALL SELECT 'worker_drawings', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.worker_drawings x
    UNION ALL SELECT 'worker_payments', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.worker_payments x
    UNION ALL SELECT 'worker_piece_jobs', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.worker_piece_jobs x
    UNION ALL SELECT 'worker_week_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.worker_week_lines x
    UNION ALL SELECT 'worker_weeks', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.worker_weeks x
    UNION ALL SELECT 'workers', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.workers x
    UNION ALL SELECT 'loan_parties', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.loan_parties x
    UNION ALL SELECT 'loan_entries', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.loan_entries x
    UNION ALL SELECT 'sales_material_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.sales_material_lines x
    UNION ALL SELECT 'sales_service_lines', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.sales_service_lines x
    UNION ALL SELECT 'service_orders', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.service_orders x
    UNION ALL SELECT 'service_order_materials', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.service_order_materials x
    UNION ALL SELECT 'used_items', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.used_items x
    UNION ALL SELECT 'custom_orders', coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) FROM public.custom_orders x
  ) backup_rows;
  RETURN jsonb_build_object('format', 'erp-business-backup', 'version', 1, 'created_at', now(), 'tables', tables, 'includes_auth_credentials', false, 'includes_image_files', false);
END $function$;
REVOKE ALL ON FUNCTION public.download_business_backup() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.download_business_backup() TO authenticated, service_role;
COMMENT ON FUNCTION public.download_business_backup() IS 'Manager-only consistent business backup. Uses fixed table queries; no dynamic SQL or client-controlled identifiers. Rejects missing identity and roles other than admin/manager.';