-- DITEO Orçamentos IA — Plataforma SaaS e inteligência comercial central
-- Migration aditiva. Não altera migrations anteriores nem concede acesso global a usuários comuns.
-- Requer aceite contratual explícito para disponibilização de dados identificáveis à administração central.

BEGIN;

CREATE TABLE IF NOT EXISTS public.platform_admins (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  granted_by UUID REFERENCES auth.users(id),
  notes TEXT
);

ALTER TABLE public.platform_admins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.platform_admins FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.platform_admins TO service_role;

ALTER TABLE public.companies
  ADD COLUMN IF NOT EXISTS platform_data_sharing_accepted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS platform_data_sharing_version TEXT;

CREATE TABLE IF NOT EXISTS public.service_areas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  state_code CHAR(2),
  country_code CHAR(2) NOT NULL DEFAULT 'BR',
  parent_id UUID REFERENCES public.service_areas(id) ON DELETE RESTRICT,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (name, state_code, country_code, parent_id)
);

CREATE TABLE IF NOT EXISTS public.company_service_areas (
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  service_area_id UUID NOT NULL REFERENCES public.service_areas(id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (company_id, service_area_id)
);

CREATE TABLE IF NOT EXISTS public.company_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID NOT NULL REFERENCES public.companies(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category_type TEXT NOT NULL CHECK (category_type IN ('business','customer','product','service')),
  parent_id UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (company_id, id),
  UNIQUE (company_id, category_type, name),
  FOREIGN KEY (company_id, parent_id)
    REFERENCES public.company_categories(company_id, id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS public.catalog_item_categories (
  company_id UUID NOT NULL,
  catalog_item_id UUID NOT NULL,
  category_id UUID NOT NULL,
  PRIMARY KEY (company_id, catalog_item_id, category_id),
  FOREIGN KEY (company_id, catalog_item_id)
    REFERENCES public.catalog_items(company_id, id) ON DELETE CASCADE,
  FOREIGN KEY (company_id, category_id)
    REFERENCES public.company_categories(company_id, id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS public.customer_categories (
  company_id UUID NOT NULL,
  customer_id UUID NOT NULL,
  category_id UUID NOT NULL,
  PRIMARY KEY (company_id, customer_id, category_id),
  FOREIGN KEY (company_id, customer_id)
    REFERENCES public.customers(company_id, id) ON DELETE CASCADE,
  FOREIGN KEY (company_id, category_id)
    REFERENCES public.company_categories(company_id, id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS public.supplier_categories (
  company_id UUID NOT NULL,
  supplier_id UUID NOT NULL,
  category_id UUID NOT NULL,
  PRIMARY KEY (company_id, supplier_id, category_id),
  FOREIGN KEY (company_id, supplier_id)
    REFERENCES public.suppliers(company_id, id) ON DELETE CASCADE,
  FOREIGN KEY (company_id, category_id)
    REFERENCES public.company_categories(company_id, id) ON DELETE RESTRICT
);

ALTER TABLE public.service_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_service_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.catalog_item_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supplier_categories ENABLE ROW LEVEL SECURITY;

-- Catálogo de áreas é compartilhado para seleção, mas apenas ativo é público a usuários autenticados.
CREATE POLICY service_areas_read_active ON public.service_areas
  FOR SELECT TO authenticated USING (active = TRUE);

CREATE POLICY company_service_areas_select ON public.company_service_areas
  FOR SELECT TO authenticated USING (public.is_company_member(company_id));
CREATE POLICY company_service_areas_insert ON public.company_service_areas
  FOR INSERT TO authenticated WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY company_service_areas_update ON public.company_service_areas
  FOR UPDATE TO authenticated
  USING (public.has_min_role(company_id, 'manager'))
  WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY company_service_areas_delete ON public.company_service_areas
  FOR DELETE TO authenticated USING (public.has_min_role(company_id, 'manager'));

CREATE POLICY company_categories_select ON public.company_categories
  FOR SELECT TO authenticated USING (public.is_company_member(company_id));
CREATE POLICY company_categories_insert ON public.company_categories
  FOR INSERT TO authenticated WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY company_categories_update ON public.company_categories
  FOR UPDATE TO authenticated
  USING (public.has_min_role(company_id, 'manager'))
  WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY company_categories_delete ON public.company_categories
  FOR DELETE TO authenticated USING (public.has_min_role(company_id, 'manager'));

CREATE POLICY catalog_item_categories_select ON public.catalog_item_categories
  FOR SELECT TO authenticated USING (public.is_company_member(company_id));
CREATE POLICY catalog_item_categories_insert ON public.catalog_item_categories
  FOR INSERT TO authenticated WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY catalog_item_categories_update ON public.catalog_item_categories
  FOR UPDATE TO authenticated
  USING (public.has_min_role(company_id, 'manager'))
  WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY catalog_item_categories_delete ON public.catalog_item_categories
  FOR DELETE TO authenticated USING (public.has_min_role(company_id, 'manager'));

CREATE POLICY customer_categories_select ON public.customer_categories
  FOR SELECT TO authenticated USING (public.is_company_member(company_id));
CREATE POLICY customer_categories_insert ON public.customer_categories
  FOR INSERT TO authenticated WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY customer_categories_update ON public.customer_categories
  FOR UPDATE TO authenticated
  USING (public.has_min_role(company_id, 'manager'))
  WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY customer_categories_delete ON public.customer_categories
  FOR DELETE TO authenticated USING (public.has_min_role(company_id, 'manager'));

CREATE POLICY supplier_categories_select ON public.supplier_categories
  FOR SELECT TO authenticated USING (public.is_company_member(company_id));
CREATE POLICY supplier_categories_insert ON public.supplier_categories
  FOR INSERT TO authenticated WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY supplier_categories_update ON public.supplier_categories
  FOR UPDATE TO authenticated
  USING (public.has_min_role(company_id, 'manager'))
  WITH CHECK (public.has_min_role(company_id, 'manager'));
CREATE POLICY supplier_categories_delete ON public.supplier_categories
  FOR DELETE TO authenticated USING (public.has_min_role(company_id, 'manager'));

GRANT SELECT ON public.service_areas TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.company_service_areas TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.company_categories TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.catalog_item_categories TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.customer_categories TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.supplier_categories TO authenticated;

CREATE OR REPLACE FUNCTION public.is_platform_admin()
RETURNS BOOLEAN
LANGUAGE SQL STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.platform_admins pa
    WHERE pa.user_id = auth.uid() AND pa.active = TRUE
  );
$$;

REVOKE ALL ON FUNCTION public.is_platform_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_platform_admin() TO authenticated;

-- Retorna diretórios centrais. Dados identificáveis só são exibidos após aceite da política
-- de compartilhamento da plataforma pela empresa. Dados operacionais permanecem tenant-scoped.
CREATE OR REPLACE FUNCTION public.platform_admin_directory()
RETURNS JSONB
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  result JSONB;
BEGIN
  IF NOT public.is_platform_admin() THEN
    RAISE EXCEPTION 'Acesso restrito à administração central da DITEO.'
      USING ERRCODE = '42501';
  END IF;

  SELECT jsonb_build_object(
    'companies', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'company_id', c.id,
        'company_name', c.name,
        'trade_name', c.trade_name,
        'created_at', c.created_at,
        'sharing_accepted', c.platform_data_sharing_accepted_at IS NOT NULL,
        'members', (
          SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'user_id', cm.user_id, 'role', cm.role, 'active', cm.active,
            'joined_at', cm.created_at
          )), '[]'::jsonb)
          FROM public.company_members cm WHERE cm.company_id = c.id
        ),
        'service_areas', (
          SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'id', sa.id, 'name', sa.name, 'state_code', sa.state_code,
            'country_code', sa.country_code
          )), '[]'::jsonb)
          FROM public.company_service_areas csa
          JOIN public.service_areas sa ON sa.id = csa.service_area_id
          WHERE csa.company_id = c.id
        ),
        'customer_count', (SELECT count(*) FROM public.customers cu WHERE cu.company_id = c.id),
        'supplier_count', (SELECT count(*) FROM public.suppliers s WHERE s.company_id = c.id),
        'quote_count', (SELECT count(*) FROM public.quotes q WHERE q.company_id = c.id)
      )) FROM public.companies c
    ), '[]'::jsonb),
    'customers', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'company_id', cu.company_id,
        'company_name', c.name,
        'customer_id', cu.id,
        'customer_name', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN cu.name ELSE NULL END,
        'email', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN cu.email ELSE NULL END,
        'phone', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN cu.phone ELSE NULL END,
        'created_at', cu.created_at,
        'categories', (
          SELECT COALESCE(jsonb_agg(cc.name), '[]'::jsonb)
          FROM public.customer_categories x
          JOIN public.company_categories cc ON cc.id = x.category_id AND cc.company_id = x.company_id
          WHERE x.company_id = cu.company_id AND x.customer_id = cu.id
        )
      )) FROM public.customers cu
      JOIN public.companies c ON c.id = cu.company_id
    ), '[]'::jsonb),
    'suppliers', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'company_id', s.company_id,
        'company_name', c.name,
        'supplier_id', s.id,
        'supplier_name', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN s.name ELSE NULL END,
        'product_prices', (
          SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'product_id', ci.id, 'product_name', ci.name,
            'purchase_price', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN ph.purchase_price ELSE NULL END,
            'quantity', ph.quantity, 'purchase_date', ph.purchase_date
          )), '[]'::jsonb)
          FROM public.price_history ph
          JOIN public.catalog_items ci ON ci.id = ph.catalog_item_id AND ci.company_id = ph.company_id
          WHERE ph.company_id = s.company_id AND ph.supplier_id = s.id
        ),
        'categories', (
          SELECT COALESCE(jsonb_agg(cc.name), '[]'::jsonb)
          FROM public.supplier_categories x
          JOIN public.company_categories cc ON cc.id = x.category_id AND cc.company_id = x.company_id
          WHERE x.company_id = s.company_id AND x.supplier_id = s.id
        )
      )) FROM public.suppliers s
      JOIN public.companies c ON c.id = s.company_id
    ), '[]'::jsonb),
    'quotes', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'company_id', q.company_id,
        'company_name', c.name,
        'quote_id', q.id,
        'quote_number', q.quote_number,
        'customer_name', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN cu.name ELSE NULL END,
        'title', q.title,
        'status', q.status,
        'sale_total', CASE WHEN c.platform_data_sharing_accepted_at IS NOT NULL THEN q.sale_total ELSE NULL END,
        'created_at', q.created_at
      )) FROM public.quotes q
      JOIN public.companies c ON c.id = q.company_id
      JOIN public.customers cu ON cu.id = q.customer_id AND cu.company_id = q.company_id
    ), '[]'::jsonb)
  ) INTO result;

  RETURN result;
END;
$$;

REVOKE ALL ON FUNCTION public.platform_admin_directory() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.platform_admin_directory() TO authenticated;

-- Concessão inicial de administrador central deve ser feita manualmente por operador confiável
-- via SQL seguro no projeto Supabase, após validar o UUID do usuário DITEO:
-- INSERT INTO public.platform_admins (user_id, notes) VALUES ('<UUID_VALIDADO>', 'Administrador central DITEO');

COMMIT;
