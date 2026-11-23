-- Starter data for «برنامج بن هائل المحاسبي» (woodworking-workshop ERP).
--
-- Why this file exists: a remix copies the database structure but none of the
-- rows that were added through the app, so a fresh copy starts with no branch,
-- no cash box and no catalog. Re-applying this script restores that starting
-- point in one step.
--
-- Rules this script follows:
--   * `code` is never written here — the database's assign_code trigger owns it.
--   * `products.opening_qty` is never written here — the product_opening_total
--     trigger derives it from product_opening_stock.
--   * Every insert is guarded by a name check, so re-running is safe.
--   * No accounts, roles or business documents are created: the first person to
--     sign up becomes administrator through the on_auth_user_created trigger.

-- 1. Program settings -------------------------------------------------------
insert into public.settings (id, company_name, currency)
values (1, 'برنامج بن هائل المحاسبي', 'ريال يمني')
on conflict (id) do update
  set company_name = excluded.company_name,
      currency = excluded.currency;

-- 2. Branch -----------------------------------------------------------------
insert into public.branches (name)
select 'الورشة'
where not exists (select 1 from public.branches);

-- 3. Main cash box ----------------------------------------------------------
insert into public.accounts (name, kind, branch_id)
select 'الصندوق الرئيسي', 'cash', b.id
from public.branches b
where b.name = 'الورشة'
  and not exists (select 1 from public.accounts a where a.name = 'الصندوق الرئيسي');

-- 4. Units ------------------------------------------------------------------
insert into public.units (name, kind)
select u.name, u.kind
from (values
  ('قطعة', 'عدد'),
  ('متر', 'طول'),
  ('كرتونة', 'عبوة'),
  ('حزمة', 'عبوة'),
  ('لتر', 'حجم'),
  ('كجم', 'وزن')
) as u(name, kind)
where not exists (select 1 from public.units x where x.name = u.name);

-- 5. Expense types ----------------------------------------------------------
insert into public.expense_types (name)
select e.name
from (values ('إيجار'), ('كهرباء'), ('صيانة')) as e(name)
where not exists (select 1 from public.expense_types x where x.name = e.name);

-- 6. Material categories ----------------------------------------------------
insert into public.material_categories (name)
select c.name
from (values ('خشب'), ('دهانات'), ('معدات'), ('لوازم')) as c(name)
where not exists (select 1 from public.material_categories x where x.name = c.name);

-- 7. Product categories -----------------------------------------------------
insert into public.product_categories (name)
select c.name
from (values ('أبواب'), ('شبابيك'), ('مطابخ')) as c(name)
where not exists (select 1 from public.product_categories x where x.name = c.name);

-- 8. Customers (walk-in plus two examples) ----------------------------------
insert into public.customers (name, phone)
select c.name, c.phone
from (values
  ('عميل نقدي', null::text),
  ('أحمد الشرعبي', null::text),
  ('محمد الحكيمي', null::text)
) as c(name, phone)
where not exists (select 1 from public.customers x where x.name = c.name);

-- 9. One example supplier ---------------------------------------------------
insert into public.suppliers (name)
select 'مورد الخشب المركزي'
where not exists (select 1 from public.suppliers);

-- 10. Materials (6): carton/packet/piece buying, exact vs bulk tracking ------
insert into public.materials
  (name, category_id, purchase_unit_id, usage_unit_id, conversion_factor,
   unit_cost, opening_qty, min_qty, stage, tracking, notes)
select
  m.name,
  (select id from public.material_categories c where c.name = m.cat),
  (select id from public.units u where u.name = m.pu),
  (select id from public.units u where u.name = m.uu),
  m.factor, 0, 0, 0, m.stage, m.tracking, m.notes
from (values
  ('خشب زان ألواح', 'خشب', 'كرتونة', 'قطعة', 10::numeric, 'النجارة', 'exact', 'ألواح زان للقطع الرئيسية'),
  ('خشب mdf ألواح', 'خشب', 'قطعة', 'قطعة', 1::numeric, 'النجارة', 'exact', 'ألواح mdf للأبواب الداخلية'),
  ('دهان أكريليك', 'دهانات', 'لتر', 'لتر', 1::numeric, 'الدهان', 'bulk', 'دهان أساسي ووجهي'),
  ('مسامير 2 بوصة', 'لوازم', 'كرتونة', 'حزمة', 20::numeric, 'النجارة', 'bulk', 'للتجميع اليدوي'),
  ('غراء خشب', 'لوازم', 'كرتونة', 'لتر', 12::numeric, 'التجميع', 'bulk', 'غراء تجميع'),
  ('مفصلات', 'معدات', 'كرتونة', 'قطعة', 50::numeric, 'التجميع', 'exact', 'مفصلات أبواب وشبابيك')
) as m(name, cat, pu, uu, factor, stage, tracking, notes)
where not exists (select 1 from public.materials x where x.name = m.name);

-- 11. Finished products (3) with wood / model / shape / color ----------------
insert into public.products
  (name, kind, category_id, unit, branch_id, sale_price, labor_cost,
   overhead_cost, other_cost, wood, model, shape, color, notes)
select
  p.name, 'finished',
  (select id from public.product_categories c where c.name = p.cat),
  'قطعة',
  (select id from public.branches b where b.name = 'الورشة'),
  0, 0, 0, 0, p.wood, p.model, p.shape, p.color, p.notes
from (values
  ('باب خشب مودرن 6 أبواب', 'أبواب', 'زان', '6 أبواب', 'مستطيل', 'بني', 'باب خشبي بتصميم مودرن'),
  ('شباك خشب 4 أقسام', 'شبابيك', 'زان', '4 أقسام', 'مستطيل', 'أبيض', 'شباك خشبي بأربعة أقسام'),
  ('خزانة مطبخ 3 أمتار', 'مطابخ', 'mdf', '3 أمتار', 'مستطيل', 'كريمي', 'خزانة مطبخ مركبة')
) as p(name, cat, wood, model, shape, color, notes)
where not exists (select 1 from public.products x where x.name = p.name);

-- 12. Recipes: 9 lines, 3 per product ---------------------------------------
insert into public.bom_lines (product_id, material_id, qty, stage)
select p.id, m.id, l.qty, l.stage
from (values
  ('باب خشب مودرن 6 أبواب', 'خشب زان ألواح', 6::numeric, 'النجارة'),
  ('باب خشب مودرن 6 أبواب', 'مسامير 2 بوصة', 2::numeric, 'التجميع'),
  ('باب خشب مودرن 6 أبواب', 'دهان أكريليك', 3::numeric, 'الدهان'),
  ('شباك خشب 4 أقسام', 'خشب mdf ألواح', 4::numeric, 'النجارة'),
  ('شباك خشب 4 أقسام', 'غراء خشب', 1::numeric, 'التجميع'),
  ('شباك خشب 4 أقسام', 'دهان أكريليك', 2::numeric, 'الدهان'),
  ('خزانة مطبخ 3 أمتار', 'خشب mdf ألواح', 8::numeric, 'النجارة'),
  ('خزانة مطبخ 3 أمتار', 'مفصلات', 12::numeric, 'التجميع'),
  ('خزانة مطبخ 3 أمتار', 'غراء خشب', 2::numeric, 'التجميع')
) as l(product, material, qty, stage)
join public.products p on p.name = l.product
join public.materials m on m.name = l.material
where not exists (
  select 1 from public.bom_lines x where x.product_id = p.id and x.material_id = m.id
);

-- 13. Managed option lists behind the product filters ------------------------
insert into public.product_options (kind, name)
select o.kind, o.name
from (values
  ('wood', 'زان'),
  ('wood', 'mdf'),
  ('wood', 'سويدي'),
  ('model', '6 أبواب'),
  ('model', '4 أقسام'),
  ('model', '3 أمتار'),
  ('shape', 'مستطيل'),
  ('shape', 'مقوس'),
  ('color', 'بني'),
  ('color', 'أبيض'),
  ('color', 'كريمي')
) as o(kind, name)
where not exists (
  select 1 from public.product_options x where x.kind = o.kind and x.name = o.name
);
