-- ============================================================
-- MIGRATION: Schéma simple -> Schéma complet Facturier Pro
-- Exécuter dans Supabase SQL Editor
-- ============================================================

-- 1. Supprimer les anciennes tables (ordre inversé pour les FK)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

DROP POLICY IF EXISTS "payments_update_company_owner" ON public.payments;
DROP POLICY IF EXISTS "payments_insert_company_owner" ON public.payments;
DROP POLICY IF EXISTS "payments_select_company_owner" ON public.payments;
DROP POLICY IF EXISTS "invoice_items_update_company_owner" ON public.invoice_items;
DROP POLICY IF EXISTS "invoice_items_insert_company_owner" ON public.invoice_items;
DROP POLICY IF EXISTS "invoice_items_select_company_owner" ON public.invoice_items;
DROP POLICY IF EXISTS "invoices_update_company_owner" ON public.invoices;
DROP POLICY IF EXISTS "invoices_insert_company_owner" ON public.invoices;
DROP POLICY IF EXISTS "invoices_select_company_owner" ON public.invoices;
DROP POLICY IF EXISTS "clients_update_company_owner" ON public.clients;
DROP POLICY IF EXISTS "clients_insert_company_owner" ON public.clients;
DROP POLICY IF EXISTS "clients_select_company_owner" ON public.clients;
DROP POLICY IF EXISTS "companies_update_own" ON public.companies;
DROP POLICY IF EXISTS "companies_insert_own" ON public.companies;
DROP POLICY IF EXISTS "companies_select_own" ON public.companies;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;

DROP TABLE IF EXISTS public.payments CASCADE;
DROP TABLE IF EXISTS public.invoice_items CASCADE;
DROP TABLE IF EXISTS public.invoices CASCADE;
DROP TABLE IF EXISTS public.clients CASCADE;
DROP TABLE IF EXISTS public.companies CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;

-- ============================================================
-- 2. Extensions
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- 3. ENUM TYPES
-- ============================================================
DO $$ BEGIN
  CREATE TYPE user_role AS ENUM ('owner', 'collaborator');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE client_type AS ENUM ('individual', 'company');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE catalog_item_type AS ENUM ('product', 'service');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE quote_status AS ENUM ('draft', 'sent', 'accepted', 'rejected', 'expired');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE invoice_status AS ENUM ('draft', 'sent', 'partially_paid', 'paid', 'overdue', 'cancelled');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE payment_method AS ENUM ('cash', 'bank_transfer', 'mobile_money', 'card', 'check', 'other');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE reminder_status AS ENUM ('pending', 'sent', 'acknowledged');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE currency_code AS ENUM ('XAF', 'EUR', 'USD');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ============================================================
-- 4. TABLES
-- ============================================================

-- COMPANIES
CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    logo_url TEXT,
    email TEXT,
    phone TEXT,
    address TEXT,
    city TEXT,
    country TEXT DEFAULT 'Cameroun',
    currency currency_code DEFAULT 'XAF',
    language TEXT DEFAULT 'fr',
    timezone TEXT DEFAULT 'Africa/Douala',
    activity_type TEXT,
    tax_id TEXT,
    trade_register TEXT,
    default_tax_rate NUMERIC(5,2) DEFAULT 19.25,
    default_payment_terms INTEGER DEFAULT 30,
    invoice_prefix TEXT DEFAULT 'FAC',
    quote_prefix TEXT DEFAULT 'DEV',
    invoice_next_number INTEGER DEFAULT 1,
    quote_next_number INTEGER DEFAULT 1,
    bank_name TEXT,
    bank_account_name TEXT,
    bank_account_number TEXT,
    bank_iban TEXT,
    mobile_money_number TEXT,
    mobile_money_provider TEXT,
    signature_url TEXT,
    stamp_url TEXT,
    payment_instructions TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- PROFILES (extends auth.users)
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    company_id UUID REFERENCES companies(id) ON DELETE SET NULL,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT,
    avatar_url TEXT,
    role user_role DEFAULT 'owner',
    is_active BOOLEAN DEFAULT TRUE,
    onboarding_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- CLIENTS
CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    client_type client_type DEFAULT 'individual',
    name TEXT NOT NULL,
    contact_name TEXT,
    email TEXT,
    phone TEXT,
    address TEXT,
    city TEXT,
    country TEXT,
    tax_id TEXT,
    notes TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_clients_company ON clients(company_id);
CREATE INDEX idx_clients_name ON clients(company_id, name);

-- CATALOG ITEMS
CREATE TABLE catalog_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    item_type catalog_item_type DEFAULT 'service',
    name TEXT NOT NULL,
    description TEXT,
    unit_price NUMERIC(15,2) NOT NULL DEFAULT 0,
    unit TEXT DEFAULT 'unité',
    default_tax_rate NUMERIC(5,2),
    sku TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_catalog_company ON catalog_items(company_id);

-- QUOTES
CREATE TABLE quotes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    quote_number TEXT NOT NULL,
    status quote_status DEFAULT 'draft',
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    validity_date DATE,
    subtotal NUMERIC(15,2) DEFAULT 0,
    total_tax NUMERIC(15,2) DEFAULT 0,
    total_discount NUMERIC(15,2) DEFAULT 0,
    total_amount NUMERIC(15,2) DEFAULT 0,
    global_discount_percent NUMERIC(5,2) DEFAULT 0,
    global_discount_amount NUMERIC(15,2) DEFAULT 0,
    notes TEXT,
    terms TEXT,
    converted_to_invoice_id UUID,
    created_by UUID REFERENCES profiles(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(company_id, quote_number)
);

CREATE INDEX idx_quotes_company ON quotes(company_id);
CREATE INDEX idx_quotes_client ON quotes(client_id);
CREATE INDEX idx_quotes_status ON quotes(company_id, status);

-- QUOTE ITEMS
CREATE TABLE quote_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    quote_id UUID NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
    catalog_item_id UUID REFERENCES catalog_items(id) ON DELETE SET NULL,
    description TEXT NOT NULL,
    quantity NUMERIC(10,2) NOT NULL DEFAULT 1,
    unit_price NUMERIC(15,2) NOT NULL DEFAULT 0,
    unit TEXT DEFAULT 'unité',
    tax_rate NUMERIC(5,2) DEFAULT 0,
    discount_percent NUMERIC(5,2) DEFAULT 0,
    discount_amount NUMERIC(15,2) DEFAULT 0,
    line_total NUMERIC(15,2) DEFAULT 0,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_quote_items_quote ON quote_items(quote_id);

-- INVOICES
CREATE TABLE invoices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    quote_id UUID REFERENCES quotes(id) ON DELETE SET NULL,
    invoice_number TEXT NOT NULL,
    status invoice_status DEFAULT 'draft',
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE,
    subtotal NUMERIC(15,2) DEFAULT 0,
    total_tax NUMERIC(15,2) DEFAULT 0,
    total_discount NUMERIC(15,2) DEFAULT 0,
    total_amount NUMERIC(15,2) DEFAULT 0,
    global_discount_percent NUMERIC(5,2) DEFAULT 0,
    global_discount_amount NUMERIC(15,2) DEFAULT 0,
    deposit_amount NUMERIC(15,2) DEFAULT 0,
    amount_paid NUMERIC(15,2) DEFAULT 0,
    amount_due NUMERIC(15,2) DEFAULT 0,
    notes TEXT,
    terms TEXT,
    payment_instructions TEXT,
    created_by UUID REFERENCES profiles(id),
    sent_at TIMESTAMPTZ,
    paid_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(company_id, invoice_number)
);

CREATE INDEX idx_invoices_company ON invoices(company_id);
CREATE INDEX idx_invoices_client ON invoices(client_id);
CREATE INDEX idx_invoices_status ON invoices(company_id, status);
CREATE INDEX idx_invoices_due_date ON invoices(company_id, due_date);

-- INVOICE ITEMS
CREATE TABLE invoice_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
    catalog_item_id UUID REFERENCES catalog_items(id) ON DELETE SET NULL,
    description TEXT NOT NULL,
    quantity NUMERIC(10,2) NOT NULL DEFAULT 1,
    unit_price NUMERIC(15,2) NOT NULL DEFAULT 0,
    unit TEXT DEFAULT 'unité',
    tax_rate NUMERIC(5,2) DEFAULT 0,
    discount_percent NUMERIC(5,2) DEFAULT 0,
    discount_amount NUMERIC(15,2) DEFAULT 0,
    line_total NUMERIC(15,2) DEFAULT 0,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoice_id);

-- PAYMENTS
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE RESTRICT,
    amount NUMERIC(15,2) NOT NULL,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    payment_method payment_method DEFAULT 'cash',
    reference TEXT,
    notes TEXT,
    created_by UUID REFERENCES profiles(id),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_payments_company ON payments(company_id);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);

-- REMINDERS
CREATE TABLE reminders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
    status reminder_status DEFAULT 'pending',
    message TEXT,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_reminders_invoice ON reminders(invoice_id);

-- AUDIT LOG
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    user_id UUID REFERENCES profiles(id),
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    action TEXT NOT NULL,
    details JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_company ON audit_logs(company_id);
CREATE INDEX idx_audit_entity ON audit_logs(entity_type, entity_id);

-- ============================================================
-- 5. FUNCTIONS
-- ============================================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_companies_updated BEFORE UPDATE ON companies FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_profiles_updated BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_clients_updated BEFORE UPDATE ON clients FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_catalog_updated BEFORE UPDATE ON catalog_items FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_quotes_updated BEFORE UPDATE ON quotes FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_invoices_updated BEFORE UPDATE ON invoices FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Recalculate invoice after payment
CREATE OR REPLACE FUNCTION recalculate_invoice_amounts()
RETURNS TRIGGER AS $$
DECLARE
    total_paid NUMERIC(15,2);
    inv RECORD;
BEGIN
    SELECT COALESCE(SUM(amount), 0) INTO total_paid
    FROM payments WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id);

    SELECT total_amount, deposit_amount INTO inv
    FROM invoices WHERE id = COALESCE(NEW.invoice_id, OLD.invoice_id);

    UPDATE invoices SET
        amount_paid = total_paid,
        amount_due = inv.total_amount - inv.deposit_amount - total_paid,
        status = CASE
            WHEN total_paid + inv.deposit_amount >= inv.total_amount THEN 'paid'::invoice_status
            WHEN total_paid > 0 OR inv.deposit_amount > 0 THEN 'partially_paid'::invoice_status
            ELSE status
        END,
        paid_at = CASE
            WHEN total_paid + inv.deposit_amount >= inv.total_amount THEN NOW()
            ELSE NULL
        END
    WHERE id = COALESCE(NEW.invoice_id, OLD.invoice_id);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_payment_recalc AFTER INSERT OR UPDATE OR DELETE ON payments
FOR EACH ROW EXECUTE FUNCTION recalculate_invoice_amounts();

-- Generate invoice number
CREATE OR REPLACE FUNCTION generate_invoice_number(p_company_id UUID)
RETURNS TEXT AS $$
DECLARE
    prefix TEXT;
    next_num INTEGER;
BEGIN
    SELECT invoice_prefix, invoice_next_number INTO prefix, next_num
    FROM companies WHERE id = p_company_id FOR UPDATE;

    UPDATE companies SET invoice_next_number = next_num + 1 WHERE id = p_company_id;

    RETURN prefix || '-' || LPAD(next_num::TEXT, 5, '0');
END;
$$ LANGUAGE plpgsql;

-- Generate quote number
CREATE OR REPLACE FUNCTION generate_quote_number(p_company_id UUID)
RETURNS TEXT AS $$
DECLARE
    prefix TEXT;
    next_num INTEGER;
BEGIN
    SELECT quote_prefix, quote_next_number INTO prefix, next_num
    FROM companies WHERE id = p_company_id FOR UPDATE;

    UPDATE companies SET quote_next_number = next_num + 1 WHERE id = p_company_id;

    RETURN prefix || '-' || LPAD(next_num::TEXT, 5, '0');
END;
$$ LANGUAGE plpgsql;

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, email)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
        NEW.email
    );
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- 6. ROW LEVEL SECURITY
-- ============================================================

ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE catalog_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Helper function
CREATE OR REPLACE FUNCTION get_user_company_id()
RETURNS UUID AS $$
    SELECT company_id FROM profiles WHERE id = auth.uid();
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- PROFILES
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (id = auth.uid());
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (id = auth.uid());
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (id = auth.uid());

-- COMPANIES
CREATE POLICY "Users can view own company" ON companies FOR SELECT USING (id = get_user_company_id());
CREATE POLICY "Owners can update company" ON companies FOR UPDATE USING (id = get_user_company_id());
CREATE POLICY "Users can create company" ON companies FOR INSERT WITH CHECK (TRUE);

-- CLIENTS
CREATE POLICY "Users can manage own clients" ON clients FOR ALL USING (company_id = get_user_company_id());

-- CATALOG
CREATE POLICY "Users can manage own catalog" ON catalog_items FOR ALL USING (company_id = get_user_company_id());

-- QUOTES
CREATE POLICY "Users can manage own quotes" ON quotes FOR ALL USING (company_id = get_user_company_id());
CREATE POLICY "Users can manage own quote items" ON quote_items FOR ALL
    USING (quote_id IN (SELECT id FROM quotes WHERE company_id = get_user_company_id()));

-- INVOICES
CREATE POLICY "Users can manage own invoices" ON invoices FOR ALL USING (company_id = get_user_company_id());
CREATE POLICY "Users can manage own invoice items" ON invoice_items FOR ALL
    USING (invoice_id IN (SELECT id FROM invoices WHERE company_id = get_user_company_id()));

-- PAYMENTS
CREATE POLICY "Users can manage own payments" ON payments FOR ALL USING (company_id = get_user_company_id());

-- REMINDERS
CREATE POLICY "Users can manage own reminders" ON reminders FOR ALL USING (company_id = get_user_company_id());

-- AUDIT
CREATE POLICY "Users can view own audit logs" ON audit_logs FOR SELECT USING (company_id = get_user_company_id());
CREATE POLICY "System can insert audit logs" ON audit_logs FOR INSERT WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 7. STORAGE
-- ============================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('company-assets', 'company-assets', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Company upload" ON storage.objects FOR INSERT
    WITH CHECK (bucket_id = 'company-assets');

CREATE POLICY "Public read" ON storage.objects FOR SELECT
    USING (bucket_id = 'company-assets');
