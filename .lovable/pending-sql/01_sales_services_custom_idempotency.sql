-- ============ Sales invoice: product lines (with source location), materials, services, trade-in ============
CREATE OR REPLACE FUNCTION public.save_sales_invoice(p jsonb)
 RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public'
AS $function$
declare v_id uuid; l jsonb; v_sub numeric := 0; v_disc numeric; v_paid numeric; v_acc uuid; v_trade numeric; v_trade_desc text; v_type text; n int := 0; u record;
BEGIN IF NOT public.can_write('sales') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  if nullif(p->>'customer_id','') is null then raise exception 'اختر العميل'; end if;
  for l in select * from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) loop
    if nullif(l->>'product_id','') is null then raise exception 'اختر المنتج في كل سطر'; end if;
    if coalesce((l->>'qty')::numeric, 0) <= 0 then raise exception 'الكمية يجب أن تكون أكبر من صفر'; end if;
    if coalesce((l->>'price')::numeric, 0) < 0 then raise exception 'السعر لا يمكن أن يكون سالباً'; end if;
    v_sub := v_sub + (l->>'qty')::numeric * coalesce((l->>'price')::numeric, 0); n := n + 1;
  end loop;
  for l in select * from jsonb_array_elements(coalesce(p->'materials','[]'::jsonb)) loop
    if nullif(l->>'material_id','') is null then raise exception 'اختر المادة / قطعة الغيار في كل سطر'; end if;
    if coalesce((l->>'qty')::numeric, 0) <= 0 then raise exception 'كمية المادة يجب أن تكون أكبر من صفر'; end if;
    if coalesce((l->>'price')::numeric, 0) < 0 then raise exception 'سعر المادة لا يمكن أن يكون سالباً'; end if;
    v_sub := v_sub + (l->>'qty')::numeric * coalesce((l->>'price')::numeric, 0); n := n + 1;
  end loop;
  for l in select * from jsonb_array_elements(coalesce(p->'services','[]'::jsonb)) loop
    if coalesce(btrim(l->>'description'),'') = '' then raise exception 'اكتب وصف الخدمة'; end if;
    if coalesce((l->>'amount')::numeric, 0) < 0 or coalesce((l->>'cost')::numeric, 0) < 0 then raise exception 'مبلغ الخدمة لا يمكن أن يكون سالباً'; end if;
    v_sub := v_sub + coalesce((l->>'amount')::numeric, 0); n := n + 1;
  end loop;
  if n = 0 then raise exception 'أضف منتجاً أو مادة أو خدمة واحدة على الأقل إلى الفاتورة'; end if;
  v_disc := coalesce(nullif(p->>'discount','')::numeric, 0);
  v_paid := coalesce(nullif(p->>'paid','')::numeric, 0);
  v_acc := nullif(p->>'account_id','')::uuid;
  v_trade := coalesce(nullif(p->>'trade_in_amount','')::numeric, 0);
  v_trade_desc := nullif(btrim(coalesce(p->>'trade_in_description','')), '');
  v_type := coalesce(nullif(p->>'sale_type',''), 'ready');
  if v_disc < 0 or v_disc > v_sub then raise exception 'الخصم يجب أن يكون بين صفر وإجمالي الفاتورة'; end if;
  if v_paid < 0 then raise exception 'المبلغ الواصل لا يمكن أن يكون سالباً'; end if;
  if v_trade < 0 then raise exception 'قيمة القطعة المستبدلة لا يمكن أن تكون سالبة'; end if;
  if v_trade > 0 and v_trade_desc is null then raise exception 'اكتب وصف القطعة القديمة المستلمة من العميل (الاستبدال)'; end if;
  if v_trade > v_sub - v_disc then raise exception 'قيمة القطعة المستبدلة أكبر من صافي الفاتورة'; end if;
  if v_paid + v_trade > v_sub - v_disc then raise exception 'المبلغ الواصل مع قيمة القطعة المستبدلة أكبر من صافي الفاتورة (المطلوب من العميل: %)', round(v_sub - v_disc - v_trade, 2); end if;
  if v_paid > 0 and v_acc is null then raise exception 'اختر الصندوق أو الحافظة لاستلام المبلغ الواصل'; end if;

  if nullif(p->>'id','') is null then
    insert into public.sales_invoices (date, branch_id, customer_id, sale_type, delivery_date, account_id, subtotal, discount, paid, status, notes, trade_in_amount, trade_in_description)
    values (coalesce(nullif(p->>'date','')::date, current_date), nullif(p->>'branch_id','')::uuid, (p->>'customer_id')::uuid,
      v_type, nullif(p->>'delivery_date','')::date, v_acc, v_sub, v_disc, v_paid,
      coalesce(nullif(p->>'status',''), case when v_type = 'order_deposit' then 'pending' else 'delivered' end),
      nullif(p->>'notes',''), v_trade, v_trade_desc)
    returning id into v_id;
  else
    v_id := (p->>'id')::uuid;
    delete from public.sales_invoice_lines where invoice_id = v_id;
    delete from public.sales_material_lines where invoice_id = v_id;
    delete from public.sales_service_lines where invoice_id = v_id;
    update public.sales_invoices set
      date = coalesce(nullif(p->>'date','')::date, date), branch_id = nullif(p->>'branch_id','')::uuid, customer_id = (p->>'customer_id')::uuid,
      sale_type = coalesce(nullif(p->>'sale_type',''), sale_type), delivery_date = nullif(p->>'delivery_date','')::date,
      account_id = v_acc, subtotal = v_sub, discount = v_disc, paid = v_paid,
      status = coalesce(nullif(p->>'status',''), status), notes = nullif(p->>'notes',''),
      trade_in_amount = v_trade, trade_in_description = v_trade_desc
    where id = v_id;
    if not found then raise exception 'الفاتورة غير موجودة أو لا تملك صلاحية تعديلها'; end if;
  end if;

  for l in select * from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) loop
    insert into public.sales_invoice_lines (invoice_id, product_id, description, qty, price, source_branch_id)
    values (v_id, (l->>'product_id')::uuid, nullif(l->>'description',''), (l->>'qty')::numeric, coalesce((l->>'price')::numeric, 0), nullif(l->>'source_branch_id','')::uuid);
  end loop;
  for l in select * from jsonb_array_elements(coalesce(p->'materials','[]'::jsonb)) loop
    insert into public.sales_material_lines (invoice_id, material_id, qty, price, unit_cost)
    select v_id, m.id, (l->>'qty')::numeric, coalesce((l->>'price')::numeric, 0), m.unit_cost / nullif(m.conversion_factor, 0)
    from public.materials m where m.id = (l->>'material_id')::uuid;
    if not found then raise exception 'مادة غير موجودة في الفاتورة'; end if;
  end loop;
  for l in select * from jsonb_array_elements(coalesce(p->'services','[]'::jsonb)) loop
    insert into public.sales_service_lines (invoice_id, description, amount, cost, service_order_id)
    values (v_id, btrim(l->>'description'), coalesce((l->>'amount')::numeric, 0), coalesce((l->>'cost')::numeric, 0), nullif(l->>'service_order_id','')::uuid);
  end loop;

  if v_trade > 0 then
    insert into public.used_items (date, customer_id, invoice_id, description, agreed_price, branch_id, notes)
    values (coalesce(nullif(p->>'date','')::date, current_date), (p->>'customer_id')::uuid, v_id, v_trade_desc, v_trade, nullif(p->>'branch_id','')::uuid, 'مستلمة كاستبدال في فاتورة بيع')
    on conflict (invoice_id) do update set date = excluded.date, customer_id = excluded.customer_id, description = excluded.description, agreed_price = excluded.agreed_price;
  else
    select id, status into u from public.used_items where invoice_id = v_id;
    if found then
      if u.status not in ('in_stock') then raise exception 'القطعة المستبدلة دخلت التجديد أو بيعت — لا يمكن إلغاء الاستبدال من الفاتورة'; end if;
      delete from public.used_items where id = u.id;
    end if;
  end if;
  return v_id;
end $function$;

-- ============ Views ============
CREATE OR REPLACE VIEW public.v_customer_ledger WITH (security_invoker = true) AS
 SELECT s.customer_id, s.date, 'فاتورة بيع '::text || s.code AS description, s.total::numeric AS charge, 0::numeric AS payment, 'sales_invoice'::text AS source, s.id AS source_id, s.created_at
   FROM sales_invoices s WHERE s.status <> 'cancelled'::text
UNION ALL
 SELECT s.customer_id, s.date, 'واصل فاتورة '::text || s.code, 0, s.paid, 'sales_paid'::text, s.id, s.created_at
   FROM sales_invoices s WHERE s.status <> 'cancelled'::text AND s.paid > 0::numeric
UNION ALL
 SELECT s.customer_id, s.date, 'قطعة مستبدلة (مقايضة) فاتورة '::text || s.code, 0, s.trade_in_amount, 'sales_trade_in'::text, s.id, s.created_at
   FROM sales_invoices s WHERE s.status <> 'cancelled'::text AND s.trade_in_amount > 0::numeric
UNION ALL
 SELECT r.customer_id, r.date, 'سند قبض '::text || r.code, 0, r.amount, 'customer_receipt'::text, r.id, r.created_at
   FROM customer_receipts r
UNION ALL
 SELECT r.customer_id, r.date, 'مرتجع مبيعات '::text || r.code, 0, r.amount, 'sales_return'::text, r.id, r.created_at
   FROM sales_returns r
UNION ALL
 SELECT r.customer_id, r.date, 'استرداد نقدي '::text || r.code, r.refund_amount, 0, 'sales_refund'::text, r.id, r.created_at
   FROM sales_returns r WHERE r.refund_amount > 0::numeric;

CREATE OR REPLACE VIEW public.v_sales_invoices WITH (security_invoker = true) AS
 SELECT s.id, s.code, s.date, s.branch_id, s.customer_id, s.sale_type, s.delivery_date, s.account_id, s.subtotal, s.discount, s.total, s.paid, s.status, s.notes, s.created_by, s.created_at, s.updated_at,
    c.name AS customer_name, c.phone AS customer_phone, b.name AS branch_name, a.name AS account_name,
    COALESCE(rc.amount, 0::numeric) AS receipts_amount,
    COALESCE(rt.amount, 0::numeric) - COALESCE(rt.refund, 0::numeric) AS returns_amount,
    CASE WHEN s.status = 'cancelled'::text THEN 0::numeric
      ELSE GREATEST(s.total - s.paid - s.trade_in_amount - COALESCE(rc.amount, 0::numeric) - (COALESCE(rt.amount, 0::numeric) - COALESCE(rt.refund, 0::numeric)), 0::numeric) END AS remaining,
    s.trade_in_amount, s.trade_in_description
   FROM sales_invoices s
     JOIN customers c ON c.id = s.customer_id
     LEFT JOIN branches b ON b.id = s.branch_id
     LEFT JOIN accounts a ON a.id = s.account_id
     LEFT JOIN ( SELECT invoice_id, sum(amount) AS amount FROM customer_receipts WHERE invoice_id IS NOT NULL GROUP BY invoice_id) rc ON rc.invoice_id = s.id
     LEFT JOIN ( SELECT invoice_id, sum(amount) AS amount, sum(refund_amount) AS refund FROM sales_returns GROUP BY invoice_id) rt ON rt.invoice_id = s.id;

CREATE OR REPLACE VIEW public.v_sales_invoice_lines WITH (security_invoker = true) AS
 SELECT l.id, l.invoice_id, l.product_id, l.description, l.qty, l.price, l.line_total, l.created_at,
    p.name AS product_name, p.code AS product_code, s.code AS invoice_code, s.date, s.customer_id, s.status, s.sale_type, s.branch_id,
    l.source_branch_id, sb.name AS source_branch_name, p.model, p.color, p.base_product_id
   FROM sales_invoice_lines l
     JOIN products p ON p.id = l.product_id
     JOIN sales_invoices s ON s.id = l.invoice_id
     LEFT JOIN branches sb ON sb.id = coalesce(l.source_branch_id, s.branch_id);

CREATE OR REPLACE VIEW public.v_sales_material_lines WITH (security_invoker = true) AS
 SELECT l.id, l.invoice_id, l.material_id, l.qty, l.price, l.unit_cost, l.line_total, l.qty * l.unit_cost AS cost, l.created_at,
   m.name AS material_name, m.code AS material_code, s.code AS invoice_code, s.date, s.customer_id, s.status, s.branch_id
 FROM sales_material_lines l JOIN materials m ON m.id = l.material_id JOIN sales_invoices s ON s.id = l.invoice_id;

CREATE OR REPLACE VIEW public.v_sales_service_lines WITH (security_invoker = true) AS
 SELECT l.id, l.invoice_id, l.description, l.amount, l.cost, l.service_order_id, l.created_at, s.code AS invoice_code, s.date, s.customer_id, s.status, s.branch_id
 FROM sales_service_lines l JOIN sales_invoices s ON s.id = l.invoice_id;

CREATE OR REPLACE VIEW public.v_service_orders WITH (security_invoker = true) AS
 SELECT o.*, c.name AS customer_name, c.phone AS customer_phone, b.name AS branch_name, si.code AS invoice_code,
   coalesce(mc.cost, 0) AS materials_cost, coalesce(mc.cost, 0) + o.labor_cost AS total_cost, o.price - coalesce(mc.cost, 0) - o.labor_cost AS margin
 FROM service_orders o JOIN customers c ON c.id = o.customer_id LEFT JOIN branches b ON b.id = o.branch_id LEFT JOIN sales_invoices si ON si.id = o.invoice_id
 LEFT JOIN (SELECT order_id, sum(qty * unit_cost) AS cost FROM service_order_materials GROUP BY order_id) mc ON mc.order_id = o.id;

CREATE OR REPLACE VIEW public.v_custom_orders WITH (security_invoker = true) AS
 SELECT o.*, c.name AS customer_name, c.phone AS customer_phone, b.name AS branch_name,
   coalesce(r.amount, 0) AS deposit, r.account_id AS deposit_account_id, GREATEST(o.total_price - coalesce(r.amount, 0), 0) AS remaining
 FROM custom_orders o JOIN customers c ON c.id = o.customer_id LEFT JOIN branches b ON b.id = o.branch_id
 LEFT JOIN (SELECT custom_order_id, sum(amount) AS amount, (array_agg(account_id ORDER BY created_at))[1] AS account_id FROM customer_receipts WHERE custom_order_id IS NOT NULL GROUP BY custom_order_id) r ON r.custom_order_id = o.id;

CREATE OR REPLACE VIEW public.v_used_items WITH (security_invoker = true) AS
 SELECT u.*, c.name AS customer_name, s.code AS invoice_code, b.name AS branch_name
 FROM used_items u LEFT JOIN customers c ON c.id = u.customer_id LEFT JOIN sales_invoices s ON s.id = u.invoice_id LEFT JOIN branches b ON b.id = u.branch_id;

GRANT SELECT ON public.v_sales_material_lines, public.v_sales_service_lines, public.v_service_orders, public.v_custom_orders, public.v_used_items TO authenticated;
GRANT ALL ON public.v_sales_material_lines, public.v_sales_service_lines, public.v_service_orders, public.v_custom_orders, public.v_used_items TO service_role;

-- ============ Service orders ============
CREATE OR REPLACE FUNCTION public.save_service_order(p jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE oid uuid := nullif(p->>'id','')::uuid; l jsonb;
BEGIN
  IF NOT (public.can_write('sales') OR public.can_write('production')) THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF nullif(p->>'customer_id','') IS NULL THEN RAISE EXCEPTION 'اختر العميل'; END IF;
  IF coalesce(btrim(p->>'item_description'),'') = '' THEN RAISE EXCEPTION 'اكتب وصف القطعة المستلمة من العميل'; END IF;
  IF coalesce(nullif(p->>'price','')::numeric,0) < 0 OR coalesce(nullif(p->>'labor_cost','')::numeric,0) < 0 THEN RAISE EXCEPTION 'المبالغ لا يمكن أن تكون سالبة'; END IF;
  IF oid IS NULL THEN
    INSERT INTO public.service_orders(date, customer_id, branch_id, kind, item_description, work_description, price, labor_cost, status, delivery_date, notes)
    VALUES (coalesce(nullif(p->>'date','')::date, current_date), (p->>'customer_id')::uuid, nullif(p->>'branch_id','')::uuid, coalesce(nullif(p->>'kind',''),'renovation'),
      btrim(p->>'item_description'), nullif(btrim(coalesce(p->>'work_description','')),''), coalesce(nullif(p->>'price','')::numeric,0), coalesce(nullif(p->>'labor_cost','')::numeric,0),
      coalesce(nullif(p->>'status',''),'received'), nullif(p->>'delivery_date','')::date, nullif(p->>'notes',''))
    RETURNING id INTO oid;
  ELSE
    UPDATE public.service_orders SET date = coalesce(nullif(p->>'date','')::date, date), customer_id = (p->>'customer_id')::uuid, branch_id = nullif(p->>'branch_id','')::uuid,
      kind = coalesce(nullif(p->>'kind',''), kind), item_description = btrim(p->>'item_description'), work_description = nullif(btrim(coalesce(p->>'work_description','')),''),
      price = coalesce(nullif(p->>'price','')::numeric,0), labor_cost = coalesce(nullif(p->>'labor_cost','')::numeric,0), status = coalesce(nullif(p->>'status',''), status),
      delivery_date = nullif(p->>'delivery_date','')::date, notes = nullif(p->>'notes','')
    WHERE id = oid;
    IF NOT FOUND THEN RAISE EXCEPTION 'أمر الصيانة غير موجود أو لا تملك صلاحية تعديله'; END IF;
  END IF;
  IF p ? 'materials' THEN
    DELETE FROM public.service_order_materials WHERE order_id = oid;
    FOR l IN SELECT * FROM jsonb_array_elements(p->'materials') LOOP
      IF nullif(l->>'material_id','') IS NULL THEN RAISE EXCEPTION 'اختر المادة في كل سطر'; END IF;
      IF coalesce(nullif(l->>'qty','')::numeric,0) <= 0 THEN RAISE EXCEPTION 'كمية كل مادة يجب أن تكون أكبر من صفر'; END IF;
      INSERT INTO public.service_order_materials(order_id, material_id, qty, unit_cost)
      SELECT oid, m.id, (l->>'qty')::numeric, m.unit_cost / nullif(m.conversion_factor, 0) FROM public.materials m WHERE m.id = (l->>'material_id')::uuid;
      IF NOT FOUND THEN RAISE EXCEPTION 'مادة غير موجودة'; END IF;
    END LOOP;
  END IF;
  RETURN oid;
END $$;

CREATE OR REPLACE FUNCTION public.issue_service_invoice(_order uuid, _account uuid, _paid numeric)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE o record; mc numeric; inv uuid;
BEGIN
  IF NOT public.can_write('sales') THEN RAISE EXCEPTION 'إصدار فاتورة الخدمة يحتاج صلاحية المبيعات' USING ERRCODE = '42501'; END IF;
  SELECT * INTO o FROM public.service_orders WHERE id = _order FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'أمر الصيانة غير موجود'; END IF;
  IF o.status = 'cancelled' THEN RAISE EXCEPTION 'الأمر ملغى'; END IF;
  IF o.invoice_id IS NOT NULL THEN RAISE EXCEPTION 'صدرت فاتورة خدمة لهذا الأمر مسبقاً'; END IF;
  IF o.price <= 0 THEN RAISE EXCEPTION 'حدد سعر الخدمة المتفق عليه مع العميل أولاً'; END IF;
  SELECT coalesce(sum(qty * unit_cost), 0) INTO mc FROM public.service_order_materials WHERE order_id = _order;
  inv := public.save_sales_invoice(jsonb_build_object(
    'date', current_date, 'customer_id', o.customer_id, 'branch_id', o.branch_id, 'sale_type', 'service', 'status', 'delivered',
    'account_id', _account, 'paid', coalesce(_paid, 0), 'notes', 'فاتورة خدمة لأمر ' || o.code, 'lines', '[]'::jsonb,
    'services', jsonb_build_array(jsonb_build_object('description', o.item_description || coalesce(' — ' || o.work_description, ''), 'amount', o.price, 'cost', mc + o.labor_cost, 'service_order_id', o.id))));
  UPDATE public.service_orders SET invoice_id = inv WHERE id = _order;
  RETURN inv;
END $$;

-- ============ Custom-made orders ============
CREATE OR REPLACE FUNCTION public.save_custom_order(p jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE oid uuid := nullif(p->>'id','')::uuid; dep numeric := coalesce(nullif(p->>'deposit','')::numeric, 0); acc uuid := nullif(p->>'account_id','')::uuid;
  tot numeric := coalesce(nullif(p->>'total_price','')::numeric, 0); d date := coalesce(nullif(p->>'date','')::date, current_date); rid uuid; c text; n int;
BEGIN
  IF NOT public.can_write('sales') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF nullif(p->>'customer_id','') IS NULL THEN RAISE EXCEPTION 'اختر العميل'; END IF;
  IF coalesce(btrim(p->>'title'),'') = '' THEN RAISE EXCEPTION 'اكتب وصف الطلب'; END IF;
  IF tot < 0 OR dep < 0 THEN RAISE EXCEPTION 'المبالغ لا يمكن أن تكون سالبة'; END IF;
  IF tot > 0 AND dep > tot THEN RAISE EXCEPTION 'العربون أكبر من سعر الطلب'; END IF;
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

REVOKE ALL ON FUNCTION public.save_service_order(jsonb), public.issue_service_invoice(uuid, uuid, numeric), public.save_custom_order(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_service_order(jsonb), public.issue_service_invoice(uuid, uuid, numeric), public.save_custom_order(jsonb) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_refinish_source_trigger(), public.check_service_order_materials(), public.check_opening_paint_ready() FROM PUBLIC, anon, authenticated;

-- ============ Idempotency (duplicate request guard) ============
CREATE OR REPLACE FUNCTION public.claim_request_key()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE k text; t bigint;
BEGIN
  BEGIN
    k := nullif(btrim(current_setting('request.headers', true)::json->>'x-idempotency-key'), '');
  EXCEPTION WHEN others THEN k := NULL;
  END;
  IF k IS NULL OR length(k) > 200 THEN RETURN NULL; END IF;
  INSERT INTO public.request_keys(key) VALUES (k) ON CONFLICT (key) DO NOTHING;
  IF NOT FOUND THEN
    SELECT txid INTO t FROM public.request_keys WHERE key = k;
    IF t IS DISTINCT FROM txid_current() THEN
      RAISE EXCEPTION 'هذه العملية سُجّلت مسبقاً — لم تُقبل البيانات المكررة.' USING ERRCODE = 'PT409';
    END IF;
  ELSIF random() < 0.02 THEN
    DELETE FROM public.request_keys WHERE created_at < now() - interval '45 days';
  END IF;
  RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.claim_request_key() FROM PUBLIC, anon, authenticated;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['accounts','branches','customers','suppliers','workers','units','material_categories','product_categories','expense_types','loan_parties',
    'materials','products','product_options','product_opening_stock','product_transfers','production_orders','production_consumption','material_issues',
    'sales_invoices','sales_returns','customer_receipts','customer_appointments','purchase_invoices','purchase_returns','supplier_payments',
    'expenses','transfers','loan_entries','worker_drawings','worker_payments','worker_piece_jobs','worker_weeks',
    'service_orders','custom_orders','used_items','settings']
  LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.%I', t || '_request_key', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE INSERT OR UPDATE OR DELETE ON public.%I FOR EACH STATEMENT EXECUTE FUNCTION public.claim_request_key()', t || '_request_key', t);
  END LOOP;
END $$;
