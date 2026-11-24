CREATE OR REPLACE FUNCTION public.reset_all_data(_confirm text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(),'admin') THEN RAISE EXCEPTION 'تصفير البيانات متاح لمدير النظام فقط' USING ERRCODE='42501'; END IF;
IF coalesce(btrim(_confirm),'')<>'تصفير' THEN RAISE EXCEPTION 'اكتب كلمة التأكيد «تصفير» بشكل صحيح'; END IF;
TRUNCATE TABLE public.sales_material_lines,public.sales_service_lines,public.service_order_materials,public.used_items,public.service_orders,public.custom_orders,public.request_keys,public.customer_appointments,public.sales_invoice_lines,public.sales_returns,public.customer_receipts,public.sales_invoices,public.purchase_invoice_lines,public.purchase_returns,public.supplier_payments,public.purchase_invoices,public.material_issues,public.production_consumption,public.production_orders,public.product_transfers,public.product_opening_stock,public.assembly_consumption,public.assembly_lines,public.bom_lines,public.products,public.product_categories,public.product_options,public.materials,public.material_categories,public.units,public.worker_piece_jobs,public.worker_week_lines,public.worker_weeks,public.worker_drawings,public.worker_payments,public.workers,public.loan_entries,public.loan_parties,public.expenses,public.expense_types,public.transfers,public.accounts,public.customers,public.suppliers;
UPDATE public.code_counters SET last_value=0 WHERE prefix<>'BR';
INSERT INTO public.audit_log(user_id,user_email,table_name,action) VALUES(auth.uid(),(SELECT email FROM public.profiles WHERE id=auth.uid()),'ALL','RESET');
END $function$;

CREATE OR REPLACE FUNCTION public.download_business_backup()
 RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
DECLARE tables jsonb := '{}'::jsonb; t text; j jsonb;
BEGIN
IF NOT public.can_delete() THEN RAISE EXCEPTION 'النسخ الاحتياطية متاحة لمدير النظام والمدير العام فقط' USING ERRCODE='42501'; END IF;
FOREACH t IN ARRAY ARRAY['customer_appointments','accounts','audit_log','bom_lines','assembly_lines','assembly_consumption','branches','code_counters','customer_receipts','customers','expense_types','expenses','material_categories','materials','material_issues','product_categories','product_options','product_opening_stock','product_transfers','production_consumption','production_orders','products','profiles','purchase_invoice_lines','purchase_invoices','purchase_returns','sales_invoice_lines','sales_invoices','sales_returns','settings','supplier_payments','suppliers','transfers','units','user_roles','user_page_blocks','worker_drawings','worker_payments','worker_piece_jobs','worker_week_lines','worker_weeks','workers','loan_parties','loan_entries','sales_material_lines','sales_service_lines','service_orders','service_order_materials','used_items','custom_orders'] LOOP
  EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) FROM public.%I x', t) INTO j;
  tables := tables || jsonb_build_object(t, j);
END LOOP;
RETURN jsonb_build_object('format','erp-business-backup','version',1,'created_at',now(),'tables',tables,'includes_auth_credentials',false,'includes_image_files',false);
END $function$;
