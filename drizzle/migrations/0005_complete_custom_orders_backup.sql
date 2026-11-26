CREATE OR REPLACE FUNCTION public.save_custom_order(p jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE oid uuid := nullif(p->>'id','')::uuid; dep numeric := coalesce(nullif(p->>'deposit','')::numeric, 0); acc uuid := nullif(p->>'account_id','')::uuid;
  tot numeric := coalesce(nullif(p->>'total_price','')::numeric, 0); d date := coalesce(nullif(p->>'date','')::date, current_date); rid uuid; c text; n int;
BEGIN
  IF NOT public.can_write('sales') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF nullif(p->>'customer_id','') IS NULL THEN RAISE EXCEPTION 'اختر العميل'; END IF;
  IF coalesce(btrim(p->>'title'),'') = '' THEN RAISE EXCEPTION 'اكتب وصف الطلب'; END IF;
  IF tot < 0 OR dep < 0 THEN RAISE EXCEPTION 'المبالغ لا يمكن أن تكون سالبة'; END IF;
  IF dep > tot THEN RAISE EXCEPTION 'العربون أكبر من سعر الطلب'; END IF;
  IF dep > 0 AND acc IS NULL THEN RAISE EXCEPTION 'اختر الصندوق الذي استلم العربون'; END IF;
  IF oid IS NULL THEN
    INSERT INTO public.custom_orders(date, customer_id, branch_id, title, measurements, specs, color, total_price, delivery_date, status, notes)
    VALUES (d, (p->>'customer_id')::uuid, nullif(p->>'branch_id','')::uuid, btrim(p->>'title'), nullif(p->>'measurements',''), nullif(p->>'specs',''), nullif(btrim(coalesce(p->>'color','')),''),
      tot, nullif(p->>'delivery_date','')::date, coalesce(nullif(p->>'status',''),'new'), nullif(p->>'notes',''))
    RETURNING id, code INTO oid, c;
  ELSE
    UPDATE public.custom_orders SET date = d, customer_id = (p->>'customer_id')::uuid, branch_id = nullif(p->>'branch_id','')::uuid, title = btrim(p->>'title'),
      measurements = nullif(p->>'measurements',''), specs = nullif(p->>'specs',''), color = nullif(btrim(coalesce(p->>'color','')),''), total_price = tot,
      delivery_date = nullif(p->>'delivery_date','')::date, status = coalesce(nullif(p->>'status',''), status), notes = nullif(p->>'notes','')
    WHERE id = oid RETURNING code INTO c;
    IF NOT FOUND THEN RAISE EXCEPTION 'الطلب غير موجود أو لا تملك صلاحية تعديله'; END IF;
  END IF;
  IF p ? 'deposit' THEN
    SELECT count(*) INTO n FROM public.customer_receipts WHERE custom_order_id = oid;
    IF n > 1 THEN RAISE EXCEPTION 'للطلب عدة سندات قبض — عدّلها من سندات قبض العملاء'; END IF;
    SELECT id INTO rid FROM public.customer_receipts WHERE custom_order_id = oid ORDER BY created_at LIMIT 1;
    IF dep > 0 THEN
      IF rid IS NULL THEN
        INSERT INTO public.customer_receipts(date, customer_id, account_id, amount, notes, custom_order_id)
        VALUES (d, (p->>'customer_id')::uuid, acc, dep, 'عربون طلب تفصيل ' || c, oid);
      ELSE
        UPDATE public.customer_receipts SET amount = dep, account_id = acc, customer_id = (p->>'customer_id')::uuid WHERE id = rid;
      END IF;
    ELSIF rid IS NOT NULL THEN
      DELETE FROM public.customer_receipts WHERE id = rid;
      GET DIAGNOSTICS n = ROW_COUNT;
      IF n = 0 THEN RAISE EXCEPTION 'إلغاء عربون مستلم يحتاج صلاحية المدير'; END IF;
    END IF;
  END IF;
  RETURN oid;
END $$;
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