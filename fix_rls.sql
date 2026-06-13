-- ============================================================
-- FIX RLS: Policies simplifiées pour Facturier Pro
-- Exécuter dans Supabase SQL Editor
-- ============================================================

-- 1. Drop TOUTES les policies existantes sur les tables de l'app,
-- quels que soient leurs noms (couvre toutes les versions du schéma).
DO $$
DECLARE r RECORD;
BEGIN
  FOR r IN
    SELECT policyname, tablename FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename IN ('profiles','companies','clients','catalog_items',
                        'quotes','quote_items','invoices','invoice_items',
                        'payments','reminders','audit_logs')
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', r.policyname, r.tablename);
  END LOOP;
END $$;

-- Storage : on ne droppe que les policies de cette app (pas de boucle,
-- pour ne pas toucher d'éventuelles policies d'autres buckets).
DROP POLICY IF EXISTS "Company upload" ON storage.objects;
DROP POLICY IF EXISTS "Public read" ON storage.objects;
DROP POLICY IF EXISTS "storage_insert" ON storage.objects;
DROP POLICY IF EXISTS "storage_select" ON storage.objects;

-- 2. ACTIVER le RLS sur toutes les tables (indispensable : sans ça,
-- les policies sont ignorées et chaque compte voit les données de tous).
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE catalog_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- 3. Drop et recréer la helper function
-- CASCADE : supprime aussi toutes les policies existantes qui dépendent
-- de cette fonction (clients_select, quotes_update, etc.) — elles sont
-- toutes recréées plus bas dans ce script.
DROP FUNCTION IF EXISTS get_user_company_id() CASCADE;

CREATE OR REPLACE FUNCTION get_user_company_id()
RETURNS UUID AS $$
  SELECT company_id FROM profiles WHERE id = auth.uid();
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- ============================================================
-- 3. PROFILES - simple, user voit/modifie son propre profil
-- ============================================================
CREATE POLICY "profiles_select" ON profiles FOR SELECT
  TO authenticated USING (id = auth.uid());

CREATE POLICY "profiles_insert" ON profiles FOR INSERT
  TO authenticated WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_update" ON profiles FOR UPDATE
  TO authenticated USING (id = auth.uid());

-- ============================================================
-- 4. COMPANIES - INSERT ouvert, SELECT/UPDATE via profile link
-- ============================================================

-- Tout utilisateur authentifié peut créer une entreprise
CREATE POLICY "companies_insert" ON companies FOR INSERT
  TO authenticated WITH CHECK (true);

-- SELECT : l'utilisateur peut voir sa propre entreprise
-- OU toute entreprise dont l'ID correspond à son profile.company_id
CREATE POLICY "companies_select" ON companies FOR SELECT
  TO authenticated USING (
    id IN (SELECT company_id FROM profiles WHERE id = auth.uid())
  );

-- UPDATE : seulement sa propre entreprise
CREATE POLICY "companies_update" ON companies FOR UPDATE
  TO authenticated USING (
    id IN (SELECT company_id FROM profiles WHERE id = auth.uid())
  );

-- ============================================================
-- 5. CLIENTS
-- ============================================================
CREATE POLICY "clients_all" ON clients FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 6. CATALOG ITEMS
-- ============================================================
CREATE POLICY "catalog_all" ON catalog_items FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 7. QUOTES
-- ============================================================
CREATE POLICY "quotes_all" ON quotes FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

CREATE POLICY "quote_items_all" ON quote_items FOR ALL
  TO authenticated USING (
    quote_id IN (SELECT id FROM quotes WHERE company_id = get_user_company_id())
  )
  WITH CHECK (
    quote_id IN (SELECT id FROM quotes WHERE company_id = get_user_company_id())
  );

-- ============================================================
-- 8. INVOICES
-- ============================================================
CREATE POLICY "invoices_all" ON invoices FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

CREATE POLICY "invoice_items_all" ON invoice_items FOR ALL
  TO authenticated USING (
    invoice_id IN (SELECT id FROM invoices WHERE company_id = get_user_company_id())
  )
  WITH CHECK (
    invoice_id IN (SELECT id FROM invoices WHERE company_id = get_user_company_id())
  );

-- ============================================================
-- 9. PAYMENTS
-- ============================================================
CREATE POLICY "payments_all" ON payments FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 10. REMINDERS
-- ============================================================
CREATE POLICY "reminders_all" ON reminders FOR ALL
  TO authenticated USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 11. AUDIT LOGS
-- ============================================================
CREATE POLICY "audit_select" ON audit_logs FOR SELECT
  TO authenticated USING (company_id = get_user_company_id());

CREATE POLICY "audit_insert" ON audit_logs FOR INSERT
  TO authenticated WITH CHECK (company_id = get_user_company_id());

-- ============================================================
-- 12. STORAGE
-- ============================================================
CREATE POLICY "storage_insert" ON storage.objects FOR INSERT
  TO authenticated WITH CHECK (bucket_id = 'company-assets');

CREATE POLICY "storage_select" ON storage.objects FOR SELECT
  TO authenticated USING (bucket_id = 'company-assets');

-- ============================================================
-- 13. VÉRIFICATION (s'affiche dans les résultats du SQL Editor)
-- rowsecurity doit être TRUE partout, et chaque profil doit avoir
-- son propre company_id (deux comptes ne doivent pas partager le même).
-- ============================================================
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('profiles','companies','clients','catalog_items',
                    'quotes','quote_items','invoices','invoice_items',
                    'payments','reminders','audit_logs')
ORDER BY tablename;
