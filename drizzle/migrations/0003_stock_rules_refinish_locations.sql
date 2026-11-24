-- ============ Stock functions ============
CREATE OR REPLACE FUNCTION public.product_stock_rows()
 RETURNS TABLE(id uuid, code text, name text, kind text, category_id uuid, branch_id uuid, size text, unit text, sale_price numeric, opening_qty numeric, active boolean, produced_qty numeric, sold_qty numeric, returned_qty numeric, reserved_qty numeric, stock numeric)
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
select pr.id,pr.code,pr.name,pr.kind,pr.category_id,pr.branch_id,pr.size,pr.unit,pr.sale_price,pr.opening_qty,pr.active,coalesce(po.qty,0),coalesce(sl.qty,0),coalesce(rt.qty,0),coalesce(rs.qty,0),
 (case when pr.kind='finished' and pr.base_product_id is null then 0 else pr.opening_qty end)+coalesce(po.qty,0)-coalesce(sl.qty,0)+coalesce(rt.qty,0)-coalesce(ac.qty,0)-coalesce(rf.qty,0)
from public.products pr
left join (select case when o.department='painting' then o.output_product_id else o.product_id end pid,sum(o.qty) qty from public.production_orders o join public.products p0 on p0.id=o.product_id where o.status='completed' and (o.department='painting' or p0.kind='semi') group by 1) po on po.pid=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered') group by l.product_id) sl on sl.product_id=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.sale_type='order_deposit' and s.status in ('pending','ready') group by l.product_id) rs on rs.product_id=pr.id
left join (select product_id,sum(qty) qty from public.sales_returns group by product_id) rt on rt.product_id=pr.id
left join (select component_id,sum(qty) qty from public.assembly_consumption group by component_id) ac on ac.component_id=pr.id
left join (select o.source_product_id pid,sum(o.qty) qty from public.production_orders o where o.source_product_id is not null and o.status<>'cancelled' group by 1) rf on rf.pid=pr.id
where public.is_member()
$function$;

CREATE OR REPLACE FUNCTION public.product_branch_stock_rows()
 RETURNS TABLE(product_id uuid, code text, name text, category_id uuid, sale_price numeric, unit text, active boolean, branch_id uuid, branch_name text, stock numeric)
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
with mv as (
select o.product_id,o.branch_id,o.qty from public.product_opening_stock o join public.products p1 on p1.id=o.product_id where not (p1.kind='finished' and p1.base_product_id is null)
union all select case when o.department='painting' then o.output_product_id else o.product_id end,o.branch_id,o.qty from public.production_orders o join public.products p0 on p0.id=o.product_id where o.status='completed' and (o.department='painting' or p0.kind='semi')
union all select o.source_product_id,o.branch_id,-o.qty from public.production_orders o where o.source_product_id is not null and o.status<>'cancelled'
union all select l.product_id,coalesce(l.source_branch_id,s.branch_id),-l.qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered')
union all select r.product_id,s.branch_id,r.qty from public.sales_returns r join public.sales_invoices s on s.id=r.invoice_id
union all select t.product_id,t.to_branch_id,t.qty from public.product_transfers t
union all select t.product_id,t.from_branch_id,-t.qty from public.product_transfers t
union all select c.component_id,c.branch_id,-c.qty from public.assembly_consumption c)
select p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name,sum(mv.qty) from mv join public.products p on p.id=mv.product_id left join public.branches b on b.id=mv.branch_id where public.is_member() group by p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name
$function$;

CREATE OR REPLACE FUNCTION public.production_stage_rows()
RETURNS TABLE(product_id uuid, branch_id uuid, in_carpentry numeric, ready_for_paint numeric, in_painting numeric)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
  WITH mv AS (
    SELECT o.product_id AS pid, o.branch_id AS bid,
      CASE WHEN o.status IN ('planned','in_progress') THEN o.qty ELSE 0 END AS c,
      CASE WHEN o.status = 'completed' THEN o.qty ELSE 0 END AS r,
      0::numeric AS p
    FROM public.production_orders o JOIN public.products pr ON pr.id = o.product_id
    WHERE o.department = 'carpentry' AND pr.kind = 'finished'
    UNION ALL
    SELECT o.product_id, o.branch_id, 0, -o.qty, CASE WHEN o.status IN ('planned','in_progress') THEN o.qty ELSE 0 END
    FROM public.production_orders o
    WHERE o.department = 'painting' AND o.status <> 'cancelled' AND o.source_product_id IS NULL
    UNION ALL
    SELECT os.product_id, os.branch_id, 0, os.qty, 0
    FROM public.product_opening_stock os JOIN public.products p ON p.id = os.product_id
    WHERE p.kind = 'finished' AND p.base_product_id IS NULL)
  SELECT mv.pid, mv.bid, sum(mv.c), sum(mv.r), sum(mv.p) FROM mv WHERE public.is_member() GROUP BY mv.pid, mv.bid
$$;

CREATE OR REPLACE FUNCTION public.check_opening_paint_ready()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') THEN PERFORM public.assert_paint_ready(old.product_id, old.branch_id); END IF;
  RETURN NULL;
END $$;
DROP TRIGGER IF EXISTS chk_opening_paint_ready ON public.product_opening_stock;
CREATE CONSTRAINT TRIGGER chk_opening_paint_ready AFTER UPDATE OR DELETE ON public.product_opening_stock
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_opening_paint_ready();

CREATE OR REPLACE FUNCTION public.material_stock_rows()
 RETURNS TABLE(id uuid, code text, name text, category_id uuid, purchase_unit_id uuid, usage_unit_id uuid, conversion_factor numeric, unit_cost numeric, opening_qty numeric, min_qty numeric, stage text, location text, active boolean, purchased_qty numeric, returned_qty numeric, consumed_usage_qty numeric, stock numeric, stock_value numeric)
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
  select m.id, m.code, m.name, m.category_id, m.purchase_unit_id, m.usage_unit_id, m.conversion_factor, m.unit_cost,
    m.opening_qty, m.min_qty, m.stage, m.location, m.active,
    coalesce(p.qty, 0), coalesce(r.qty, 0), coalesce(c.qty, 0),
    m.opening_qty + coalesce(p.qty, 0) - coalesce(r.qty, 0) - coalesce(c.qty, 0) / m.conversion_factor,
    (m.opening_qty + coalesce(p.qty, 0) - coalesce(r.qty, 0) - coalesce(c.qty, 0) / m.conversion_factor) * m.unit_cost
  from public.materials m
  left join (select l.material_id, sum(l.qty) as qty from public.purchase_invoice_lines l group by l.material_id) p on p.material_id = m.id
  left join (select x.material_id, sum(x.qty) as qty from public.purchase_returns x group by x.material_id) r on r.material_id = m.id
  left join (select u.material_id, sum(u.qty) as qty from (
      select x.material_id, x.qty from public.production_consumption x
      union all select i.material_id, i.qty from public.material_issues i
      union all select sm.material_id, sm.qty from public.sales_material_lines sm join public.sales_invoices s on s.id = sm.invoice_id where s.status <> 'cancelled'
      union all select so.material_id, so.qty from public.service_order_materials so join public.service_orders o on o.id = so.order_id where o.status <> 'cancelled'
    ) u group by u.material_id) c on c.material_id = m.id
  where public.can_read('purchases') or public.can_read('production') or public.can_read('sales')
$function$;

DROP TRIGGER IF EXISTS chk_mat_sales_lines ON public.sales_material_lines;
CREATE CONSTRAINT TRIGGER chk_mat_sales_lines AFTER INSERT OR UPDATE OR DELETE ON public.sales_material_lines
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_material_trigger();
DROP TRIGGER IF EXISTS chk_mat_service_lines ON public.service_order_materials;
CREATE CONSTRAINT TRIGGER chk_mat_service_lines AFTER INSERT OR UPDATE OR DELETE ON public.service_order_materials
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_material_trigger();

CREATE OR REPLACE FUNCTION public.check_service_order_materials()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE mid uuid;
BEGIN
  FOR mid IN SELECT DISTINCT material_id FROM public.service_order_materials WHERE order_id = new.id LOOP
    PERFORM public.assert_material_stock(mid);
  END LOOP;
  RETURN NULL;
END $$;
DROP TRIGGER IF EXISTS chk_service_order_status ON public.service_orders;
CREATE CONSTRAINT TRIGGER chk_service_order_status AFTER UPDATE ON public.service_orders
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_service_order_materials();

CREATE OR REPLACE FUNCTION public.check_product_line_trigger()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare b uuid;
begin
  if TG_OP in ('UPDATE','DELETE') then
    perform public.assert_product_stock(old.product_id);
    select coalesce(old.source_branch_id, branch_id) into b from public.sales_invoices where id = old.invoice_id;
    if b is not null then perform public.assert_product_bucket(old.product_id, b); end if;
  end if;
  if TG_OP in ('INSERT','UPDATE') then
    perform public.assert_product_stock(new.product_id);
    select coalesce(new.source_branch_id, branch_id) into b from public.sales_invoices where id = new.invoice_id;
    if b is not null then perform public.assert_product_bucket(new.product_id, b); end if;
  end if;
  return null;
end $function$;

CREATE OR REPLACE FUNCTION public.check_invoice_products_trigger()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare r record; mid uuid;
begin
  for r in select distinct product_id, source_branch_id from public.sales_invoice_lines where invoice_id = new.id loop
    perform public.assert_product_stock(r.product_id);
    if coalesce(r.source_branch_id, new.branch_id) is not null then perform public.assert_product_bucket(r.product_id, coalesce(r.source_branch_id, new.branch_id)); end if;
    if r.source_branch_id is null and old.branch_id is not null and old.branch_id is distinct from new.branch_id then perform public.assert_product_bucket(r.product_id, old.branch_id); end if;
  end loop;
  for mid in select distinct material_id from public.sales_material_lines where invoice_id = new.id loop
    perform public.assert_material_stock(mid);
  end loop;
  return null;
end $function$;

-- ============ Refinish (recolor) ============
CREATE OR REPLACE FUNCTION public.validate_production_path()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE pr record; src record;
BEGIN
IF TG_OP = 'UPDATE' AND old.department IS DISTINCT FROM new.department THEN
  RAISE EXCEPTION 'لا يمكن نقل أمر الإنتاج بين قسم النجارة وقسم الدهان — أنشئ أمراً جديداً';
END IF;
SELECT id, kind, active, base_product_id INTO pr FROM public.products WHERE id = new.product_id;
IF new.department = 'painting' THEN
  IF pr.id IS NULL OR pr.kind <> 'finished' OR pr.base_product_id IS NOT NULL THEN
    RAISE EXCEPTION 'أمر الدهان يكون على منتج أساسي (بدون لون) أتمّ مرحلة الصنفرة';
  END IF;
  new.color := nullif(btrim(new.color), '');
  IF new.color IS NULL THEN RAISE EXCEPTION 'حدد لون دفعة الدهان'; END IF;
  IF new.source_product_id IS NOT NULL THEN
    SELECT id, base_product_id, color, name INTO src FROM public.products WHERE id = new.source_product_id;
    IF src.id IS NULL OR src.base_product_id IS DISTINCT FROM new.product_id THEN
      RAISE EXCEPTION 'إعادة التشطيب تكون لمنتج ملوّن من نفس المنتج الأساسي';
    END IF;
    IF lower(btrim(coalesce(src.color, ''))) = lower(new.color) THEN
      RAISE EXCEPTION 'اللون الجديد مطابق للون الحالي «%» — اختر لوناً مختلفاً', src.color;
    END IF;
  END IF;
  new.production_path := 'direct';
  new.source_branch_id := NULL;
  IF new.stage IS NOT NULL AND new.stage NOT IN ('تجهيز وأساس','دهان وتلوين','تشطيب نهائي') THEN new.stage := NULL; END IF;
  IF new.status = 'completed' AND (TG_OP = 'INSERT' OR new.output_product_id IS NULL OR old.color IS DISTINCT FROM new.color OR old.product_id IS DISTINCT FROM new.product_id) THEN
    new.output_product_id := public.ensure_product_variant(new.product_id, new.color);
  END IF;
  RETURN new;
END IF;
IF new.source_product_id IS NOT NULL THEN RAISE EXCEPTION 'إعادة التشطيب تتم من قسم الدهان فقط'; END IF;
IF pr.base_product_id IS NOT NULL THEN
  RAISE EXCEPTION 'أمر النجارة يكون على المنتج الأساسي (بدون لون) — اللون يُحدد لاحقاً في أمر الدهان';
END IF;
new.color := NULL;
new.output_product_id := NULL;
IF new.stage IS NOT NULL AND new.stage NOT IN ('نجارة وتقطيع','تجميع','صنفرة') THEN new.stage := NULL; END IF;
IF new.production_path = 'assembly' THEN
  IF NOT EXISTS(SELECT 1 FROM public.products WHERE id = new.product_id AND kind = 'finished' AND active) THEN RAISE EXCEPTION 'أمر التجميع يحتاج منتجاً تام الصنع نشطاً'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.assembly_lines WHERE product_id = new.product_id) THEN RAISE EXCEPTION 'عرّف القطع النصف مصنعة في مكونات المنتج أولاً'; END IF;
  IF EXISTS(SELECT 1 FROM public.production_consumption WHERE order_id = new.id AND notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج') THEN RAISE EXCEPTION 'أمر التجميع لا يقبل استهلاك مواد أولية يدوياً'; END IF;
END IF;
RETURN new;
END $$;

CREATE OR REPLACE FUNCTION public.check_refinish_source_trigger()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
BEGIN
  IF new.source_product_id IS NOT NULL AND new.status <> 'cancelled' THEN
    PERFORM public.assert_product_stock(new.source_product_id);
    PERFORM public.assert_product_bucket(new.source_product_id, new.branch_id);
  END IF;
  RETURN NULL;
END $$;
DROP TRIGGER IF EXISTS chk_refinish_source ON public.production_orders;
CREATE CONSTRAINT TRIGGER chk_refinish_source AFTER INSERT OR UPDATE ON public.production_orders
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_refinish_source_trigger();

CREATE OR REPLACE FUNCTION public.save_production_order(p jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE oid uuid := nullif(p->>'id','')::uuid; l jsonb; dept text := coalesce(nullif(p->>'department',''), 'carpentry'); d date := coalesce(nullif(p->>'date','')::date, current_date);
BEGIN
  IF NOT public.can_write('production') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF dept NOT IN ('carpentry','painting') THEN RAISE EXCEPTION 'قسم الإنتاج غير معروف'; END IF;
  IF nullif(p->>'product_id','') IS NULL THEN RAISE EXCEPTION 'اختر المنتج'; END IF;
  IF coalesce(nullif(p->>'qty','')::numeric, 0) <= 0 THEN RAISE EXCEPTION 'الكمية يجب أن تكون أكبر من صفر'; END IF;
  IF oid IS NULL THEN
    INSERT INTO public.production_orders(date, product_id, qty, due_date, branch_id, status, stage, notes, production_path, source_branch_id, department, color, source_product_id)
    VALUES (d, (p->>'product_id')::uuid, (p->>'qty')::numeric, nullif(p->>'due_date','')::date, nullif(p->>'branch_id','')::uuid,
      coalesce(nullif(p->>'status',''), 'planned'), nullif(p->>'stage',''), nullif(p->>'notes',''), coalesce(nullif(p->>'production_path',''), 'direct'),
      nullif(p->>'source_branch_id','')::uuid, dept, nullif(btrim(p->>'color'),''), nullif(p->>'source_product_id','')::uuid)
    RETURNING id INTO oid;
  ELSE
    UPDATE public.production_orders SET date = d, product_id = (p->>'product_id')::uuid, qty = (p->>'qty')::numeric, due_date = nullif(p->>'due_date','')::date,
      branch_id = nullif(p->>'branch_id','')::uuid, status = coalesce(nullif(p->>'status',''), status), stage = nullif(p->>'stage',''), notes = nullif(p->>'notes',''),
      production_path = coalesce(nullif(p->>'production_path',''), 'direct'), source_branch_id = nullif(p->>'source_branch_id','')::uuid, department = dept, color = nullif(btrim(p->>'color'),''),
      source_product_id = CASE WHEN p ? 'source_product_id' THEN nullif(p->>'source_product_id','')::uuid ELSE source_product_id END
    WHERE id = oid;
    IF NOT FOUND THEN RAISE EXCEPTION 'أمر الإنتاج غير موجود أو لا تملك صلاحية تعديله'; END IF;
  END IF;
  IF p ? 'materials' THEN
    DELETE FROM public.production_consumption WHERE order_id = oid AND notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج';
    FOR l IN SELECT * FROM jsonb_array_elements(p->'materials') LOOP
      IF nullif(l->>'material_id','') IS NULL THEN RAISE EXCEPTION 'اختر المادة في كل سطر'; END IF;
      IF coalesce(nullif(l->>'qty','')::numeric, 0) <= 0 THEN RAISE EXCEPTION 'كمية كل مادة يجب أن تكون أكبر من صفر'; END IF;
      INSERT INTO public.production_consumption(date, order_id, material_id, qty, stage, notes)
      VALUES (d, oid, (l->>'material_id')::uuid, (l->>'qty')::numeric, nullif(l->>'stage',''), nullif(l->>'notes',''));
    END LOOP;
  END IF;
  RETURN oid;
END $$;

CREATE OR REPLACE FUNCTION public.complete_production_order(_order uuid, _qty numeric)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE o record; k text; last_stage text; nid uuid;
BEGIN
  IF NOT public.can_write('production') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  SELECT * INTO o FROM public.production_orders WHERE id = _order FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'أمر الإنتاج غير موجود'; END IF;
  IF o.status IN ('completed','cancelled') THEN RAISE EXCEPTION 'الأمر % مكتمل أو ملغى مسبقاً', o.code; END IF;
  IF _qty IS NULL OR _qty <= 0 THEN RAISE EXCEPTION 'أدخل الكمية المنجزة'; END IF;
  IF _qty > o.qty + 0.0005 THEN RAISE EXCEPTION 'الكمية المنجزة أكبر من كمية الأمر (%)', round(o.qty, 3); END IF;
  SELECT kind INTO k FROM public.products WHERE id = o.product_id;
  last_stage := CASE WHEN o.department = 'painting' THEN 'تشطيب نهائي' WHEN k = 'semi' THEN 'نجارة وتقطيع' ELSE 'صنفرة' END;
  IF _qty >= o.qty - 0.0005 THEN
    UPDATE public.production_orders SET status = 'completed', stage = last_stage WHERE id = _order;
    RETURN _order;
  END IF;
  INSERT INTO public.production_orders(date, product_id, qty, due_date, branch_id, status, stage, notes, production_path, source_branch_id, department, color, parent_order_id, source_product_id)
  VALUES (o.date, o.product_id, _qty, o.due_date, o.branch_id, 'completed', last_stage, concat('دفعة منجزة من الأمر ', o.code), o.production_path, o.source_branch_id, o.department, o.color, o.id, o.source_product_id)
  RETURNING id INTO nid;
  INSERT INTO public.production_consumption(date, order_id, material_id, qty, stage, notes)
  SELECT c.date, nid, c.material_id, c.qty * _qty / o.qty, c.stage, c.notes FROM public.production_consumption c
  WHERE c.order_id = o.id AND c.notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج';
  UPDATE public.production_consumption SET qty = qty * (o.qty - _qty) / o.qty
  WHERE order_id = o.id AND notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج';
  UPDATE public.production_orders SET qty = o.qty - _qty, status = 'in_progress' WHERE id = o.id;
  RETURN nid;
END $$;