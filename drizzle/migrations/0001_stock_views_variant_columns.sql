CREATE OR REPLACE VIEW public.v_product_stock WITH (security_invoker = true) AS
SELECT r.id, r.code, r.name, r.kind, r.category_id, r.branch_id, r.size, r.unit,
  r.sale_price::numeric(14,2) AS sale_price, r.opening_qty::numeric(14,3) AS opening_qty, r.active,
  r.produced_qty, r.sold_qty, r.returned_qty, r.reserved_qty, r.stock,
  p.base_product_id, p.model, p.color
FROM public.product_stock_rows() r(id, code, name, kind, category_id, branch_id, size, unit, sale_price, opening_qty, active, produced_qty, sold_qty, returned_qty, reserved_qty, stock)
LEFT JOIN public.products p ON p.id = r.id;

CREATE OR REPLACE VIEW public.v_product_branch_stock WITH (security_invoker = true) AS
SELECT r.product_id, r.code, r.name, r.category_id, r.sale_price::numeric(14,2) AS sale_price, r.unit, r.active, r.branch_id, r.branch_name, r.stock,
  p.base_product_id, p.model, p.color, p.kind
FROM public.product_branch_stock_rows() r(product_id, code, name, category_id, sale_price, unit, active, branch_id, branch_name, stock)
LEFT JOIN public.products p ON p.id = r.product_id;