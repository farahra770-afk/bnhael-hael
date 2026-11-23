-- 1) Product identity: base products (no color) + colored finished variants
ALTER TABLE public.products ADD COLUMN IF NOT EXISTS base_product_id uuid REFERENCES public.products(id) ON DELETE RESTRICT;
CREATE UNIQUE INDEX IF NOT EXISTS products_variant_color_key ON public.products (base_product_id, lower(btrim(color))) WHERE base_product_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS products_base_product_idx ON public.products (base_product_id);
COMMENT ON COLUMN public.products.base_product_id IS 'Colored finished variant created by painting orders; points to the uncolored base product (name + model).';
COMMENT ON COLUMN public.products.wood IS 'DEPRECATED: products are identified by name + model (+ optional size); color lives on painted variants.';
COMMENT ON COLUMN public.products.shape IS 'DEPRECATED: products are identified by name + model (+ optional size).';
COMMENT ON COLUMN public.products.category_id IS 'DEPRECATED: product type was removed from the product card; kept for older records.';

-- 2) Production departments
ALTER TABLE public.production_orders ADD COLUMN IF NOT EXISTS department text NOT NULL DEFAULT 'carpentry';
ALTER TABLE public.production_orders ADD CONSTRAINT production_orders_department_check CHECK (department IN ('carpentry','painting'));
ALTER TABLE public.production_orders ADD COLUMN IF NOT EXISTS color text;
ALTER TABLE public.production_orders ADD COLUMN IF NOT EXISTS output_product_id uuid REFERENCES public.products(id) ON DELETE RESTRICT;
ALTER TABLE public.production_orders ADD COLUMN IF NOT EXISTS parent_order_id uuid REFERENCES public.production_orders(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS production_orders_department_idx ON public.production_orders (department, status);
CREATE INDEX IF NOT EXISTS production_orders_product_idx ON public.production_orders (product_id);
CREATE INDEX IF NOT EXISTS production_orders_output_idx ON public.production_orders (output_product_id);
COMMENT ON COLUMN public.production_orders.department IS 'carpentry = cutting/assembly/sanding (ends in ready-for-painting); painting = prep/paint/finish (ends in colored finished stock).';

-- 3) Variant naming and creation
CREATE OR REPLACE FUNCTION public.product_variant_name(_name text, _model text, _color text)
RETURNS text LANGUAGE sql STABLE SET search_path TO 'public' AS $$
  SELECT concat_ws(' - ', nullif(btrim(_name), ''), nullif(btrim(_model), ''), nullif(btrim(_color), ''))
$$;

CREATE OR REPLACE FUNCTION public.ensure_product_variant(_base uuid, _color text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE b record; c text := nullif(btrim(_color), ''); vid uuid;
BEGIN
  IF NOT public.can_write('production') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF c IS NULL THEN RAISE EXCEPTION 'اختر اللون'; END IF;
  SELECT * INTO b FROM public.products WHERE id = _base;
  IF NOT FOUND THEN RAISE EXCEPTION 'المنتج الأساسي غير موجود'; END IF;
  IF b.base_product_id IS NOT NULL THEN RAISE EXCEPTION 'اختر المنتج الأساسي (بدون لون)'; END IF;
  IF b.kind <> 'finished' THEN RAISE EXCEPTION 'القطع النصف مصنعة لا تُدهن كمنتج تام'; END IF;
  SELECT id INTO vid FROM public.products WHERE base_product_id = _base AND lower(btrim(color)) = lower(c);
  IF vid IS NULL THEN
    INSERT INTO public.products(name, kind, category_id, size, unit, branch_id, sale_price, labor_cost, overhead_cost, other_cost, active, image_url, model, color, base_product_id)
    VALUES (public.product_variant_name(b.name, b.model, c), 'finished', b.category_id, b.size, b.unit, b.branch_id, b.sale_price, 0, 0, 0, true, b.image_url, b.model, c, _base)
    ON CONFLICT DO NOTHING RETURNING id INTO vid;
    IF vid IS NULL THEN SELECT id INTO vid FROM public.products WHERE base_product_id = _base AND lower(btrim(color)) = lower(c); END IF;
  END IF;
  INSERT INTO public.product_options(kind, name)
  SELECT 'color', c WHERE NOT EXISTS (SELECT 1 FROM public.product_options WHERE kind = 'color' AND lower(btrim(name)) = lower(c));
  RETURN vid;
END $$;

-- 4) Stage balances: in carpentry / ready for painting / in painting (per base product and branch)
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
    WHERE o.department = 'painting' AND o.status <> 'cancelled')
  SELECT mv.pid, mv.bid, sum(mv.c), sum(mv.r), sum(mv.p) FROM mv WHERE public.is_member() GROUP BY mv.pid, mv.bid
$$;

CREATE OR REPLACE VIEW public.v_production_stage_stock WITH (security_invoker = true) AS
SELECT s.product_id, p.code, p.name, p.model, p.size, p.active, s.branch_id, b.name AS branch_name,
  s.in_carpentry, s.ready_for_paint, s.in_painting
FROM public.production_stage_rows() s
JOIN public.products p ON p.id = s.product_id
LEFT JOIN public.branches b ON b.id = s.branch_id;

CREATE OR REPLACE FUNCTION public.assert_paint_ready(_product uuid, _branch uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE s numeric; n text; bn text;
BEGIN
  IF _product IS NULL THEN RETURN; END IF;
  SELECT coalesce(sum(r.ready_for_paint), 0) INTO s FROM public.production_stage_rows() r WHERE r.product_id = _product AND r.branch_id IS NOT DISTINCT FROM _branch;
  IF s < -0.0005 THEN
    SELECT concat_ws(' - ', name, model) INTO n FROM public.products WHERE id = _product;
    SELECT name INTO bn FROM public.branches WHERE id = _branch;
    RAISE EXCEPTION 'الرصيد الجاهز للدهان من «%» في «%» غير كافٍ (الكمية الزائدة: %). أتمّ الصنفرة لكمية أكبر أو قلّل كمية الدهان.', n, coalesce(bn, 'المخزن العام'), round(-s, 3);
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.check_paint_ready_trigger()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') THEN PERFORM public.assert_paint_ready(old.product_id, old.branch_id); END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN PERFORM public.assert_paint_ready(new.product_id, new.branch_id); END IF;
  RETURN null;
END $$;

DROP TRIGGER IF EXISTS chk_paint_ready ON public.production_orders;
CREATE CONSTRAINT TRIGGER chk_paint_ready AFTER INSERT OR UPDATE OR DELETE ON public.production_orders
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_paint_ready_trigger();

-- 5) Order validation per department
CREATE OR REPLACE FUNCTION public.validate_production_path()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE pr record;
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
  new.production_path := 'direct';
  new.source_branch_id := NULL;
  IF new.stage IS NOT NULL AND new.stage NOT IN ('تجهيز وأساس','دهان وتلوين','تشطيب نهائي') THEN new.stage := NULL; END IF;
  IF new.status = 'completed' AND (TG_OP = 'INSERT' OR new.output_product_id IS NULL OR old.color IS DISTINCT FROM new.color OR old.product_id IS DISTINCT FROM new.product_id) THEN
    new.output_product_id := public.ensure_product_variant(new.product_id, new.color);
  END IF;
  RETURN new;
END IF;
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

-- 6) BOM auto-consumption applies to carpentry orders only (painting materials are issued on the order)
CREATE OR REPLACE FUNCTION public.production_auto_consume()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $function$
DECLARE l record; changed boolean;
BEGIN
IF new.department = 'painting' THEN RETURN null; END IF;
changed:=TG_OP='INSERT';
IF TG_OP='UPDATE' THEN changed:=old.status IS DISTINCT FROM new.status OR old.qty<>new.qty OR old.product_id<>new.product_id OR old.production_path<>new.production_path OR old.source_branch_id IS DISTINCT FROM new.source_branch_id; END IF;
IF NOT changed THEN RETURN null; END IF;
FOR l IN SELECT component_id FROM public.assembly_consumption WHERE order_id=new.id UNION SELECT component_id FROM public.assembly_lines WHERE product_id=new.product_id ORDER BY component_id LOOP
PERFORM 1 FROM public.products WHERE id=l.component_id FOR UPDATE;
END LOOP;
IF new.status='completed' THEN
IF new.production_path='assembly' THEN
IF TG_OP='INSERT' OR old.status<>'completed' OR old.production_path<>'assembly' OR old.product_id<>new.product_id THEN
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
INSERT INTO public.assembly_consumption(order_id,component_id,branch_id,qty) SELECT new.id,component_id,new.source_branch_id,qty*new.qty FROM public.assembly_lines WHERE product_id=new.product_id;
ELSE
UPDATE public.assembly_consumption SET qty=qty/old.qty*new.qty,branch_id=new.source_branch_id WHERE order_id=new.id;
END IF;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
ELSE
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
INSERT INTO public.production_consumption(date,order_id,material_id,qty,stage,notes)
SELECT coalesce(new.completed_at,current_date),new.id,b.material_id,b.qty*new.qty-coalesce((SELECT sum(c.qty) FROM public.production_consumption c WHERE c.order_id=new.id AND c.material_id=b.material_id),0),b.stage,'صرف تلقائي حسب مكونات المنتج'
FROM (SELECT material_id,sum(qty) qty,min(stage) stage FROM public.bom_lines WHERE product_id=new.product_id GROUP BY material_id) b
WHERE b.qty*new.qty-coalesce((SELECT sum(c.qty) FROM public.production_consumption c WHERE c.order_id=new.id AND c.material_id=b.material_id),0)>0;
END IF;
ELSE
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
END IF;
RETURN null;
END $function$;

-- 7) Finished stock: semi parts from carpentry, colored products from completed painting orders
CREATE OR REPLACE FUNCTION public.product_stock_rows()
 RETURNS TABLE(id uuid, code text, name text, kind text, category_id uuid, branch_id uuid, size text, unit text, sale_price numeric, opening_qty numeric, active boolean, produced_qty numeric, sold_qty numeric, returned_qty numeric, reserved_qty numeric, stock numeric)
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
select pr.id,pr.code,pr.name,pr.kind,pr.category_id,pr.branch_id,pr.size,pr.unit,pr.sale_price,pr.opening_qty,pr.active,coalesce(po.qty,0),coalesce(sl.qty,0),coalesce(rt.qty,0),coalesce(rs.qty,0),pr.opening_qty+coalesce(po.qty,0)-coalesce(sl.qty,0)+coalesce(rt.qty,0)-coalesce(ac.qty,0)
from public.products pr
left join (select case when o.department='painting' then o.output_product_id else o.product_id end pid,sum(o.qty) qty from public.production_orders o join public.products p0 on p0.id=o.product_id where o.status='completed' and (o.department='painting' or p0.kind='semi') group by 1) po on po.pid=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered') group by l.product_id) sl on sl.product_id=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.sale_type='order_deposit' and s.status in ('pending','ready') group by l.product_id) rs on rs.product_id=pr.id
left join (select product_id,sum(qty) qty from public.sales_returns group by product_id) rt on rt.product_id=pr.id
left join (select component_id,sum(qty) qty from public.assembly_consumption group by component_id) ac on ac.component_id=pr.id where public.is_member()
$function$;

CREATE OR REPLACE FUNCTION public.product_branch_stock_rows()
 RETURNS TABLE(product_id uuid, code text, name text, category_id uuid, sale_price numeric, unit text, active boolean, branch_id uuid, branch_name text, stock numeric)
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
AS $function$
with mv as (
select o.product_id,o.branch_id,o.qty from public.product_opening_stock o
union all select case when o.department='painting' then o.output_product_id else o.product_id end,o.branch_id,o.qty from public.production_orders o join public.products p0 on p0.id=o.product_id where o.status='completed' and (o.department='painting' or p0.kind='semi')
union all select l.product_id,s.branch_id,-l.qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered')
union all select r.product_id,s.branch_id,r.qty from public.sales_returns r join public.sales_invoices s on s.id=r.invoice_id
union all select t.product_id,t.to_branch_id,t.qty from public.product_transfers t
union all select t.product_id,t.from_branch_id,-t.qty from public.product_transfers t
union all select c.component_id,c.branch_id,-c.qty from public.assembly_consumption c)
select p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name,sum(mv.qty) from mv join public.products p on p.id=mv.product_id left join public.branches b on b.id=mv.branch_id where public.is_member() group by p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name
$function$;

CREATE OR REPLACE FUNCTION public.check_branch_source_trigger()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare b uuid; pid uuid;
begin
  if TG_TABLE_NAME = 'production_orders' then
    pid := case when old.department = 'painting' then old.output_product_id else old.product_id end;
    perform public.assert_product_stock(pid);
    if old.branch_id is not null then perform public.assert_product_bucket(pid, old.branch_id); end if;
  elsif TG_TABLE_NAME = 'sales_returns' then
    perform public.assert_product_stock(old.product_id);
    select branch_id into b from public.sales_invoices where id = old.invoice_id;
    if b is not null then perform public.assert_product_bucket(old.product_id, b); end if;
  elsif TG_TABLE_NAME = 'products' then
    if old.branch_id is not null then perform public.assert_product_bucket(old.id, old.branch_id); end if;
    perform public.assert_product_stock(old.id);
  end if;
  return null;
end $function$;

-- 8) Only colored finished products are sold
CREATE OR REPLACE FUNCTION public.validate_finished_sale()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
BEGIN
IF NOT EXISTS(SELECT 1 FROM public.products WHERE id=new.product_id AND kind='finished') THEN RAISE EXCEPTION 'القطع النصف مصنعة لا تباع في فواتير المنتجات الجاهزة'; END IF;
IF EXISTS(SELECT 1 FROM public.products WHERE id=new.product_id AND base_product_id IS NULL) THEN RAISE EXCEPTION 'المنتج الأساسي بدون لون لا يُباع — اختر المنتج التام باللون (الصنف - الموديل - اللون)'; END IF;
RETURN new;
END $function$;

CREATE OR REPLACE FUNCTION public.validate_product_kind_usage()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
BEGIN
IF new.base_product_id IS DISTINCT FROM old.base_product_id THEN RAISE EXCEPTION 'لا يمكن تغيير ارتباط المنتج الملوّن بمنتجه الأساسي'; END IF;
IF new.base_product_id IS NOT NULL AND new.kind <> 'finished' THEN RAISE EXCEPTION 'المنتج الملوّن يبقى منتجاً تاماً'; END IF;
IF new.kind IS DISTINCT FROM old.kind AND (EXISTS(SELECT 1 FROM public.assembly_lines WHERE product_id=new.id OR component_id=new.id) OR EXISTS(SELECT 1 FROM public.assembly_consumption WHERE component_id=new.id) OR EXISTS(SELECT 1 FROM public.sales_invoice_lines WHERE product_id=new.id) OR EXISTS(SELECT 1 FROM public.production_orders WHERE product_id=new.id) OR EXISTS(SELECT 1 FROM public.products WHERE base_product_id=new.id)) THEN RAISE EXCEPTION 'لا يمكن تغيير نوع منتج مرتبط بأوامر إنتاج أو مبيعات أو تجميع أو ألوان'; END IF;
RETURN new;
END $function$;

-- 9) Product save: carpentry-stage BOM only, colored variants follow their base
CREATE OR REPLACE FUNCTION public.save_product_full(p jsonb)
 RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public'
AS $function$
declare pid uuid:=nullif(p->>'id','')::uuid; l jsonb; n int;
BEGIN IF NOT public.can_write('production') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
if pid is not null and exists(select 1 from public.products where id=pid and base_product_id is not null) then raise exception 'هذا منتج ملوّن ناتج عن الدهان — عدّل منتجه الأساسي'; end if;
if coalesce(btrim(p->>'name'),'')='' then raise exception 'اكتب اسم الصنف / المنتج'; end if;
if coalesce(p->>'unit','')='' then raise exception 'اختر وحدة الإنتاج'; end if;
if coalesce(nullif(p->>'sale_price','')::numeric,0)<0 or coalesce(nullif(p->>'labor_cost','')::numeric,0)<0 or coalesce(nullif(p->>'overhead_cost','')::numeric,0)<0 or coalesce(nullif(p->>'other_cost','')::numeric,0)<0 then raise exception 'الأسعار والتكاليف لا يمكن أن تكون سالبة'; end if;
select count(*)-count(distinct (x->>'material_id')||'|'||coalesce(x->>'stage','')) into n from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) x;
if n>0 then raise exception 'توجد مادة مكررة في نفس المرحلة'; end if;
for l in select * from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) loop
if not exists(select 1 from public.materials m where m.id=nullif(l->>'material_id','')::uuid) then raise exception 'مادة غير موجودة في قائمة المكونات'; end if;
if coalesce(l->>'stage','') in ('الدهان','التشطيب','تجهيز وأساس','دهان وتلوين','تشطيب نهائي') then raise exception 'مواد المنتج الأساسي خاصة بالنجارة والتجميع والصنفرة — مواد الدهان تُصرف على أمر الدهان'; end if;
end loop;
if pid is null then
insert into public.products(name,kind,category_id,size,unit,branch_id,sale_price,labor_cost,overhead_cost,other_cost,notes,active,image_url,wood,model,shape,color)
values(btrim(p->>'name'),coalesce(nullif(p->>'kind',''),'finished'),nullif(p->>'category_id','')::uuid,nullif(p->>'size',''),p->>'unit',nullif(p->>'branch_id','')::uuid,coalesce(nullif(p->>'sale_price','')::numeric,0),coalesce(nullif(p->>'labor_cost','')::numeric,0),coalesce(nullif(p->>'overhead_cost','')::numeric,0),coalesce(nullif(p->>'other_cost','')::numeric,0),nullif(p->>'notes',''),coalesce((p->>'active')::boolean,true),nullif(p->>'image_url',''),nullif(btrim(p->>'wood'),''),nullif(btrim(p->>'model'),''),nullif(btrim(p->>'shape'),''),null) returning id into pid;
else
update public.products set name=btrim(p->>'name'),kind=coalesce(nullif(p->>'kind',''),'finished'),category_id=case when p ? 'category_id' then nullif(p->>'category_id','')::uuid else category_id end,size=nullif(p->>'size',''),unit=p->>'unit',branch_id=nullif(p->>'branch_id','')::uuid,sale_price=coalesce(nullif(p->>'sale_price','')::numeric,0),labor_cost=coalesce(nullif(p->>'labor_cost','')::numeric,0),overhead_cost=coalesce(nullif(p->>'overhead_cost','')::numeric,0),other_cost=coalesce(nullif(p->>'other_cost','')::numeric,0),notes=nullif(p->>'notes',''),active=coalesce((p->>'active')::boolean,true),image_url=case when p ? 'image_url' then nullif(p->>'image_url','') else image_url end,
  wood=case when p ? 'wood' then nullif(btrim(p->>'wood'),'') else wood end,
  model=case when p ? 'model' then nullif(btrim(p->>'model'),'') else model end,
  shape=case when p ? 'shape' then nullif(btrim(p->>'shape'),'') else shape end,
  color=null
where id=pid;
if not found then raise exception 'لا تملك صلاحية تعديل هذا المنتج'; end if;
update public.products v set name=public.product_variant_name(b.name,b.model,v.color), model=b.model, size=b.size, unit=b.unit, category_id=b.category_id, image_url=coalesce(v.image_url,b.image_url)
from public.products b where b.id=pid and v.base_product_id=pid;
end if;
perform public.save_product_bom(pid,coalesce(p->'lines','[]'::jsonb));
if p ? 'assembly_lines' then
 delete from public.assembly_lines where product_id=pid;
 for l in select * from jsonb_array_elements(p->'assembly_lines') loop
 insert into public.assembly_lines(product_id,component_id,qty) values(pid,nullif(l->>'component_id','')::uuid,(l->>'qty')::numeric);
 end loop;
end if;
return pid;
end $function$;

-- 10) Atomic order save (header + issued materials) and (partial) completion
CREATE OR REPLACE FUNCTION public.save_production_order(p jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE oid uuid := nullif(p->>'id','')::uuid; l jsonb; dept text := coalesce(nullif(p->>'department',''), 'carpentry'); d date := coalesce(nullif(p->>'date','')::date, current_date);
BEGIN
  IF NOT public.can_write('production') THEN RAISE EXCEPTION 'غير مصرح بتنفيذ هذه العملية' USING ERRCODE = '42501'; END IF;
  IF dept NOT IN ('carpentry','painting') THEN RAISE EXCEPTION 'قسم الإنتاج غير معروف'; END IF;
  IF nullif(p->>'product_id','') IS NULL THEN RAISE EXCEPTION 'اختر المنتج'; END IF;
  IF coalesce(nullif(p->>'qty','')::numeric, 0) <= 0 THEN RAISE EXCEPTION 'الكمية يجب أن تكون أكبر من صفر'; END IF;
  IF oid IS NULL THEN
    INSERT INTO public.production_orders(date, product_id, qty, due_date, branch_id, status, stage, notes, production_path, source_branch_id, department, color)
    VALUES (d, (p->>'product_id')::uuid, (p->>'qty')::numeric, nullif(p->>'due_date','')::date, nullif(p->>'branch_id','')::uuid,
      coalesce(nullif(p->>'status',''), 'planned'), nullif(p->>'stage',''), nullif(p->>'notes',''), coalesce(nullif(p->>'production_path',''), 'direct'),
      nullif(p->>'source_branch_id','')::uuid, dept, nullif(btrim(p->>'color'),''))
    RETURNING id INTO oid;
  ELSE
    UPDATE public.production_orders SET date = d, product_id = (p->>'product_id')::uuid, qty = (p->>'qty')::numeric, due_date = nullif(p->>'due_date','')::date,
      branch_id = nullif(p->>'branch_id','')::uuid, status = coalesce(nullif(p->>'status',''), status), stage = nullif(p->>'stage',''), notes = nullif(p->>'notes',''),
      production_path = coalesce(nullif(p->>'production_path',''), 'direct'), source_branch_id = nullif(p->>'source_branch_id','')::uuid, department = dept, color = nullif(btrim(p->>'color'),'')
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
  INSERT INTO public.production_orders(date, product_id, qty, due_date, branch_id, status, stage, notes, production_path, source_branch_id, department, color, parent_order_id)
  VALUES (o.date, o.product_id, _qty, o.due_date, o.branch_id, 'completed', last_stage, concat('دفعة منجزة من الأمر ', o.code), o.production_path, o.source_branch_id, o.department, o.color, o.id)
  RETURNING id INTO nid;
  INSERT INTO public.production_consumption(date, order_id, material_id, qty, stage, notes)
  SELECT c.date, nid, c.material_id, c.qty * _qty / o.qty, c.stage, c.notes FROM public.production_consumption c
  WHERE c.order_id = o.id AND c.notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج';
  UPDATE public.production_consumption SET qty = qty * (o.qty - _qty) / o.qty
  WHERE order_id = o.id AND notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج';
  UPDATE public.production_orders SET qty = o.qty - _qty, status = 'in_progress' WHERE id = o.id;
  RETURN nid;
END $$;

-- 11) Stage costing views
CREATE OR REPLACE VIEW public.v_production_order_costs WITH (security_invoker = true) AS
SELECT o.id, o.code, o.date, o.department, o.product_id, o.output_product_id, o.color, o.qty, o.status, o.stage, o.branch_id, o.completed_at,
  coalesce(c.cost, 0) AS material_cost,
  CASE WHEN o.qty > 0 THEN coalesce(c.cost, 0) / o.qty ELSE 0 END AS material_unit_cost
FROM public.production_orders o
LEFT JOIN (SELECT pc.order_id, sum(pc.qty / m.conversion_factor * m.unit_cost) AS cost
  FROM public.production_consumption pc JOIN public.materials m ON m.id = pc.material_id GROUP BY pc.order_id) c ON c.order_id = o.id;

CREATE OR REPLACE VIEW public.v_product_stage_costs WITH (security_invoker = true) AS
WITH oc AS (
  SELECT o.department, o.product_id, o.output_product_id, o.qty,
    coalesce((SELECT sum(c.qty / m.conversion_factor * m.unit_cost) FROM public.production_consumption c JOIN public.materials m ON m.id = c.material_id WHERE c.order_id = o.id), 0) AS cost
  FROM public.production_orders o WHERE o.status = 'completed'),
carp AS (SELECT product_id, sum(cost) AS cost, sum(qty) AS q FROM oc WHERE department = 'carpentry' GROUP BY product_id),
pbase AS (SELECT product_id, sum(cost) AS cost, sum(qty) AS q FROM oc WHERE department = 'painting' GROUP BY product_id),
pvar AS (SELECT output_product_id AS pid, sum(cost) AS cost, sum(qty) AS q FROM oc WHERE department = 'painting' AND output_product_id IS NOT NULL GROUP BY output_product_id),
bom AS (SELECT bl.product_id, sum(bl.qty / m.conversion_factor * m.unit_cost) AS cost FROM public.bom_lines bl JOIN public.materials m ON m.id = bl.material_id GROUP BY bl.product_id),
x AS (
  SELECT p.id, p.code, p.name, p.model, p.color, p.base_product_id, b.id AS base_id, p.sale_price,
    coalesce(bom.cost, 0) AS carpentry_planned_cost,
    CASE WHEN carp.q > 0 THEN carp.cost / carp.q ELSE coalesce(bom.cost, 0) END AS carpentry_unit_cost,
    coalesce(carp.q, 0) > 0 AS carpentry_actual,
    CASE WHEN p.base_product_id IS NOT NULL AND pvar.q > 0 THEN pvar.cost / pvar.q WHEN pbase.q > 0 THEN pbase.cost / pbase.q ELSE 0 END AS painting_unit_cost,
    coalesce(CASE WHEN p.base_product_id IS NOT NULL THEN pvar.q ELSE pbase.q END, 0) AS painted_qty,
    coalesce(carp.q, 0) AS sanded_qty,
    b.labor_cost + b.overhead_cost + b.other_cost AS other_unit_cost
  FROM public.products p
  JOIN public.products b ON b.id = coalesce(p.base_product_id, p.id)
  LEFT JOIN carp ON carp.product_id = b.id
  LEFT JOIN bom ON bom.product_id = b.id
  LEFT JOIN pbase ON pbase.product_id = b.id
  LEFT JOIN pvar ON pvar.pid = p.id)
SELECT x.*, x.carpentry_unit_cost + x.painting_unit_cost + x.other_unit_cost AS total_unit_cost,
  x.sale_price - (x.carpentry_unit_cost + x.painting_unit_cost + x.other_unit_cost) AS unit_margin
FROM x;

CREATE OR REPLACE VIEW public.v_product_costs WITH (security_invoker = true) AS
SELECT pr.id, pr.code, pr.name, pr.sale_price,
  coalesce(bp.labor_cost, pr.labor_cost) AS labor_cost,
  coalesce(bp.overhead_cost, pr.overhead_cost) AS overhead_cost,
  coalesce(bp.other_cost, pr.other_cost) AS other_cost,
  mc.material_cost,
  mc.material_cost + coalesce(bp.labor_cost, pr.labor_cost) + coalesce(bp.overhead_cost, pr.overhead_cost) + coalesce(bp.other_cost, pr.other_cost) AS unit_cost,
  pr.sale_price - (mc.material_cost + coalesce(bp.labor_cost, pr.labor_cost) + coalesce(bp.overhead_cost, pr.overhead_cost) + coalesce(bp.other_cost, pr.other_cost)) AS unit_margin
FROM public.products pr
LEFT JOIN public.products bp ON bp.id = pr.base_product_id
LEFT JOIN (SELECT bl.product_id, sum(bl.qty / m.conversion_factor * m.unit_cost) AS material_cost
  FROM public.bom_lines bl JOIN public.materials m ON m.id = bl.material_id GROUP BY bl.product_id) b ON b.product_id = pr.id
LEFT JOIN public.v_product_stage_costs sc ON sc.id = pr.id AND pr.base_product_id IS NOT NULL
CROSS JOIN LATERAL (SELECT CASE WHEN pr.base_product_id IS NULL THEN coalesce(b.material_cost, 0)
  ELSE coalesce(sc.carpentry_unit_cost, 0) + coalesce(sc.painting_unit_cost, 0) END AS material_cost) mc;

CREATE OR REPLACE VIEW public.v_consumption WITH (security_invoker = true) AS
SELECT c.id, c.code, c.date, c.order_id, c.material_id, c.qty, c.stage, c.notes, c.created_by, c.created_at, c.updated_at,
  m.name AS material_name, m.unit_cost, m.conversion_factor, c.qty / m.conversion_factor * m.unit_cost AS cost,
  o.code AS order_code, o.product_id, pr.name AS product_name, o.department, o.color
FROM public.production_consumption c
JOIN public.materials m ON m.id = c.material_id
JOIN public.production_orders o ON o.id = c.order_id
JOIN public.products pr ON pr.id = o.product_id;

-- 12) Access
GRANT SELECT ON public.v_production_stage_stock, public.v_production_order_costs, public.v_product_stage_costs TO authenticated;
GRANT ALL ON public.v_production_stage_stock, public.v_production_order_costs, public.v_product_stage_costs TO service_role;
REVOKE ALL ON FUNCTION public.production_stage_rows() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.assert_paint_ready(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.ensure_product_variant(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.save_production_order(jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.complete_production_order(uuid, numeric) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.production_stage_rows(), public.ensure_product_variant(uuid, text), public.save_production_order(jsonb), public.complete_production_order(uuid, numeric), public.product_variant_name(text, text, text) TO authenticated, service_role;