-- ============================================================
-- MIGRATION V2 — Facturier Pro
-- À exécuter dans le SQL Editor de Supabase (idempotent).
--
-- Contenu :
--   1. Statut de devis 'converted' (corrige la conversion devis→facture)
--   2. Libellé de taxe personnalisable par entreprise (tax_name)
--   3. Multi-entreprises : owner_id + policies adaptées
-- ============================================================

-- ── 1. Statut 'converted' pour les devis ─────────────────────
ALTER TYPE quote_status ADD VALUE IF NOT EXISTS 'converted';

-- ── 2. Libellé de taxe personnalisé (TVA, IGS, GST…) ─────────
ALTER TABLE companies ADD COLUMN IF NOT EXISTS tax_name TEXT NOT NULL DEFAULT 'TVA';

-- ── 3. Multi-entreprises ─────────────────────────────────────
-- Chaque entreprise a un propriétaire ; profiles.company_id devient
-- l'entreprise ACTIVE (celle dont les données sont affichées).
ALTER TABLE companies ADD COLUMN IF NOT EXISTS owner_id UUID REFERENCES auth.users(id);

-- Backfill : les entreprises existantes appartiennent à l'utilisateur
-- dont le profil pointe vers elles.
UPDATE companies c
SET owner_id = p.id
FROM profiles p
WHERE p.company_id = c.id
  AND c.owner_id IS NULL;

-- Policies companies : un utilisateur voit et gère TOUTES ses entreprises
-- (pas seulement l'active), pour permettre le sélecteur d'entreprise.
DROP POLICY IF EXISTS "companies_insert" ON companies;
DROP POLICY IF EXISTS "companies_select" ON companies;
DROP POLICY IF EXISTS "companies_update" ON companies;

CREATE POLICY "companies_insert" ON companies FOR INSERT
  TO authenticated WITH CHECK (owner_id = auth.uid());

CREATE POLICY "companies_select" ON companies FOR SELECT
  TO authenticated USING (
    owner_id = auth.uid()
    OR id IN (SELECT company_id FROM profiles WHERE id = auth.uid())
  );

CREATE POLICY "companies_update" ON companies FOR UPDATE
  TO authenticated USING (owner_id = auth.uid());

-- Les policies des autres tables (clients, invoices, quotes…) restent
-- scopées sur l'entreprise ACTIVE via get_user_company_id() : en
-- basculant d'entreprise, l'utilisateur voit les données de celle-ci.

-- ── Vérification ─────────────────────────────────────────────
SELECT c.name,
       c.tax_name,
       u.email AS proprietaire,
       (c.id IN (SELECT company_id FROM profiles WHERE id = c.owner_id)) AS active
FROM companies c
LEFT JOIN auth.users u ON u.id = c.owner_id
ORDER BY u.email, c.name;
