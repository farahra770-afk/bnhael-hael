-- ============ 1) Showroom / workshop stock locations ============
ALTER TABLE public.branches ADD COLUMN IF NOT EXISTS kind text NOT NULL DEFAULT 'workshop';
ALTER TABLE public.branches DROP CONSTRAINT IF EXISTS branches_kind_check;
ALTER TABLE public.branches ADD CONSTRAINT branches_kind_check CHECK (kind IN ('showroom','workshop','other'));
COMMENT ON COLUMN public.branches.kind IS 'showroom = display hall (immediate delivery), workshop = back workshop warehouse, other = any other store.';

ALTER TABLE public.sales_invoice_lines ADD COLUMN IF NOT EXISTS source_branch_id uuid REFERENCES public.branches(id) ON DELETE RESTRICT;
COMMENT ON COLUMN public.sales_invoice_lines.source_branch_id IS 'Location the sold quantity is taken from (showroom or workshop); NULL = invoice branch.';

-- ============ 2) Trade-in, material lines, service lines ============
ALTER TABLE public.sales_invoices ADD COLUMN IF NOT EXISTS trade_in_amount numeric NOT NULL DEFAULT 0;
ALTER TABLE public.sales_invoices ADD COLUMN IF NOT EXISTS trade_in_description text;
ALTER TABLE public.sales_invoices DROP CONSTRAINT IF EXISTS sales_invoices_trade_in_check;
ALTER TABLE public.sales_invoices ADD CONSTRAINT sales_invoices_trade_in_check CHECK (trade_in_amount >= 0 AND paid + trade_in_amount <= subtotal - discount);
ALTER TABLE public.sales_invoices DROP CONSTRAINT IF EXISTS sales_invoices_sale_type_check;
ALTER TABLE public.sales_invoices ADD CONSTRAINT sales_invoices_sale_type_check CHECK (sale_type IN ('order_deposit','ready_deposit','ready','service'));

CREATE TABLE IF NOT EXISTS public.sales_material_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id uuid NOT NULL REFERENCES public.sales_invoices(id) ON DELETE CASCADE,
  material_id uuid NOT NULL REFERENCES public.materials(id) ON DELETE RESTRICT,
  qty numeric NOT NULL CHECK (qty > 0),
  price numeric NOT NULL DEFAULT 0 CHECK (price >= 0),
  unit_cost numeric NOT NULL DEFAULT 0 CHECK (unit_cost >= 0),
  line_total numeric GENERATED ALWAYS AS (qty * price) STORED,
  created_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.sales_material_lines IS 'Raw materials / spare parts sold on a sales invoice; qty in the material usage unit, unit_cost snapshot per usage unit.';
CREATE INDEX IF NOT EXISTS sales_material_lines_invoice_idx ON public.sales_material_lines(invoice_id);
CREATE INDEX IF NOT EXISTS sales_material_lines_material_idx ON public.sales_material_lines(material_id);

CREATE TABLE IF NOT EXISTS public.service_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text,
  date date NOT NULL DEFAULT current_date,
  customer_id uuid NOT NULL REFERENCES public.customers(id) ON DELETE RESTRICT,
  branch_id uuid REFERENCES public.branches(id) ON DELETE SET NULL,
  kind text NOT NULL DEFAULT 'renovation' CHECK (kind IN ('renovation','maintenance','service')),
  item_description text NOT NULL,
  work_description text,
  price numeric NOT NULL DEFAULT 0 CHECK (price >= 0),
  labor_cost numeric NOT NULL DEFAULT 0 CHECK (labor_cost >= 0),
  status text NOT NULL DEFAULT 'received' CHECK (status IN ('received','in_progress','ready','delivered','cancelled')),
  delivery_date date,
  invoice_id uuid REFERENCES public.sales_invoices(id) ON DELETE SET NULL,
  notes text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.service_orders IS 'Customer-owned furniture renovation/maintenance jobs: materials + labor, invoiced as a service; the item is never company stock.';

CREATE TABLE IF NOT EXISTS public.service_order_materials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES public.service_orders(id) ON DELETE CASCADE,
  material_id uuid NOT NULL REFERENCES public.materials(id) ON DELETE RESTRICT,
  qty numeric NOT NULL CHECK (qty > 0),
  unit_cost numeric NOT NULL DEFAULT 0 CHECK (unit_cost >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS service_order_materials_order_idx ON public.service_order_materials(order_id);
CREATE INDEX IF NOT EXISTS service_order_materials_material_idx ON public.service_order_materials(material_id);

CREATE TABLE IF NOT EXISTS public.sales_service_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id uuid NOT NULL REFERENCES public.sales_invoices(id) ON DELETE CASCADE,
  description text NOT NULL,
  amount numeric NOT NULL DEFAULT 0 CHECK (amount >= 0),
  cost numeric NOT NULL DEFAULT 0 CHECK (cost >= 0),
  service_order_id uuid REFERENCES public.service_orders(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS sales_service_lines_invoice_idx ON public.sales_service_lines(invoice_id);

CREATE TABLE IF NOT EXISTS public.used_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text,
  date date NOT NULL DEFAULT current_date,
  customer_id uuid REFERENCES public.customers(id) ON DELETE SET NULL,
  invoice_id uuid UNIQUE REFERENCES public.sales_invoices(id) ON DELETE CASCADE,
  description text NOT NULL,
  agreed_price numeric NOT NULL DEFAULT 0 CHECK (agreed_price >= 0),
  branch_id uuid REFERENCES public.branches(id) ON DELETE SET NULL,
  status text NOT NULL DEFAULT 'in_stock' CHECK (status IN ('in_stock','refurbishing','ready','sold','scrapped')),
  sale_price numeric CHECK (sale_price IS NULL OR sale_price >= 0),
  notes text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.used_items IS 'Used / refurbish store: old furniture taken from customers as trade-in (offset against a new sale).';

-- ============ 3) Refinish / recolor ============
ALTER TABLE public.production_orders ADD COLUMN IF NOT EXISTS source_product_id uuid REFERENCES public.products(id) ON DELETE RESTRICT;
COMMENT ON COLUMN public.production_orders.source_product_id IS 'Refinish orders: the colored finished product taken from stock (old color); output is the same base product in the new color.';

-- ============ 4) Custom-made orders with deposit ============
CREATE TABLE IF NOT EXISTS public.custom_orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text,
  date date NOT NULL DEFAULT current_date,
  customer_id uuid NOT NULL REFERENCES public.customers(id) ON DELETE RESTRICT,
  branch_id uuid REFERENCES public.branches(id) ON DELETE SET NULL,
  title text NOT NULL,
  measurements text,
  specs text,
  color text,
  total_price numeric NOT NULL DEFAULT 0 CHECK (total_price >= 0),
  delivery_date date,
  status text NOT NULL DEFAULT 'new' CHECK (status IN ('new','in_production','ready','delivered','cancelled')),
  notes text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.custom_orders IS 'Internal follow-up of custom-made furniture orders (measurements, specs, deposit, delivery); deposits are customer receipts linked by custom_order_id.';
ALTER TABLE public.customer_receipts ADD COLUMN IF NOT EXISTS custom_order_id uuid REFERENCES public.custom_orders(id) ON DELETE RESTRICT;
CREATE INDEX IF NOT EXISTS customer_receipts_custom_order_idx ON public.customer_receipts(custom_order_id);

-- ============ 5) Idempotency keys ============
CREATE TABLE IF NOT EXISTS public.request_keys (
  key text PRIMARY KEY,
  user_id uuid DEFAULT auth.uid(),
  txid bigint NOT NULL DEFAULT txid_current(),
  created_at timestamptz NOT NULL DEFAULT now()
);
COMMENT ON TABLE public.request_keys IS 'One row per accepted save request (x-idempotency-key header); a repeated key from another transaction is rejected as a duplicate.';

-- ============ grants + RLS ============
GRANT SELECT, INSERT, UPDATE, DELETE ON public.sales_material_lines, public.sales_service_lines, public.service_orders, public.service_order_materials, public.used_items, public.custom_orders TO authenticated;
GRANT ALL ON public.sales_material_lines, public.sales_service_lines, public.service_orders, public.service_order_materials, public.used_items, public.custom_orders, public.request_keys TO service_role;
REVOKE ALL ON public.request_keys FROM anon, authenticated;

ALTER TABLE public.sales_material_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_service_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_order_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.used_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.request_keys ENABLE ROW LEVEL SECURITY;

CREATE POLICY "module read" ON public.sales_material_lines FOR SELECT TO authenticated USING (public.can_read('sales'));
CREATE POLICY "module insert" ON public.sales_material_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'));
CREATE POLICY "module update" ON public.sales_material_lines FOR UPDATE TO authenticated USING (public.can_write('sales')) WITH CHECK (public.can_write('sales'));
CREATE POLICY "module delete" ON public.sales_material_lines FOR DELETE TO authenticated USING (public.can_write('sales'));

CREATE POLICY "module read" ON public.sales_service_lines FOR SELECT TO authenticated USING (public.can_read('sales'));
CREATE POLICY "module insert" ON public.sales_service_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'));
CREATE POLICY "module update" ON public.sales_service_lines FOR UPDATE TO authenticated USING (public.can_write('sales')) WITH CHECK (public.can_write('sales'));
CREATE POLICY "module delete" ON public.sales_service_lines FOR DELETE TO authenticated USING (public.can_write('sales'));

CREATE POLICY "module read" ON public.service_orders FOR SELECT TO authenticated USING (public.can_read('sales') OR public.can_read('production'));
CREATE POLICY "module insert" ON public.service_orders FOR INSERT TO authenticated WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "module update" ON public.service_orders FOR UPDATE TO authenticated USING (public.can_write('sales') OR public.can_write('production')) WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "managers delete" ON public.service_orders FOR DELETE TO authenticated USING (public.can_delete());

CREATE POLICY "module read" ON public.service_order_materials FOR SELECT TO authenticated USING (public.can_read('sales') OR public.can_read('production'));
CREATE POLICY "module insert" ON public.service_order_materials FOR INSERT TO authenticated WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "module update" ON public.service_order_materials FOR UPDATE TO authenticated USING (public.can_write('sales') OR public.can_write('production')) WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "module delete" ON public.service_order_materials FOR DELETE TO authenticated USING (public.can_write('sales') OR public.can_write('production'));

CREATE POLICY "module read" ON public.used_items FOR SELECT TO authenticated USING (public.can_read('sales') OR public.can_read('production'));
CREATE POLICY "module insert" ON public.used_items FOR INSERT TO authenticated WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "module update" ON public.used_items FOR UPDATE TO authenticated USING (public.can_write('sales') OR public.can_write('production')) WITH CHECK (public.can_write('sales') OR public.can_write('production'));
CREATE POLICY "managers delete" ON public.used_items FOR DELETE TO authenticated USING (public.can_delete());

CREATE POLICY "module read" ON public.custom_orders FOR SELECT TO authenticated USING (public.can_read('sales'));
CREATE POLICY "module insert" ON public.custom_orders FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'));
CREATE POLICY "module update" ON public.custom_orders FOR UPDATE TO authenticated USING (public.can_write('sales')) WITH CHECK (public.can_write('sales'));
CREATE POLICY "managers delete" ON public.custom_orders FOR DELETE TO authenticated USING (public.can_delete());

-- Sales staff sell spare parts, so they can see the materials list.
CREATE POLICY "sales read materials" ON public.materials FOR SELECT TO authenticated USING (public.can_read('sales'));

-- codes, touch, audit
CREATE TRIGGER service_orders_code BEFORE INSERT ON public.service_orders FOR EACH ROW EXECUTE FUNCTION public.assign_code('SRV');
CREATE TRIGGER service_orders_touch BEFORE UPDATE ON public.service_orders FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER service_orders_audit AFTER INSERT OR UPDATE OR DELETE ON public.service_orders FOR EACH ROW EXECUTE FUNCTION public.audit_row();
CREATE TRIGGER used_items_code BEFORE INSERT ON public.used_items FOR EACH ROW EXECUTE FUNCTION public.assign_code('USED');
CREATE TRIGGER used_items_touch BEFORE UPDATE ON public.used_items FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER used_items_audit AFTER INSERT OR UPDATE OR DELETE ON public.used_items FOR EACH ROW EXECUTE FUNCTION public.audit_row();
CREATE TRIGGER custom_orders_code BEFORE INSERT ON public.custom_orders FOR EACH ROW EXECUTE FUNCTION public.assign_code('CUS');
CREATE TRIGGER custom_orders_touch BEFORE UPDATE ON public.custom_orders FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER custom_orders_audit AFTER INSERT OR UPDATE OR DELETE ON public.custom_orders FOR EACH ROW EXECUTE FUNCTION public.audit_row();
CREATE TRIGGER sales_material_lines_audit AFTER INSERT OR UPDATE OR DELETE ON public.sales_material_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();
CREATE TRIGGER sales_service_lines_audit AFTER INSERT OR UPDATE OR DELETE ON public.sales_service_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();
CREATE TRIGGER service_order_materials_audit AFTER INSERT OR UPDATE OR DELETE ON public.service_order_materials FOR EACH ROW EXECUTE FUNCTION public.audit_row();