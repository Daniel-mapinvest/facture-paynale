-- ============================================================
-- PAYNALA FACTURE — Synchronisation base de données ⇄ code
-- À exécuter dans Supabase → SQL Editor (projet utntpfgomblvurgdeqxn).
-- Idempotent : peut être relancé sans risque.
--
-- Corrige le bug "la création (entreprise / service) échoue" :
-- le code envoie les colonnes owner_id et tax_name, et le statut
-- de devis 'converted', qui n'existent pas encore dans la base.
-- Sans ces colonnes, la création d'entreprise (onboarding) échoue,
-- donc l'utilisateur n'a pas d'entreprise valide → la création
-- d'articles du catalogue (produits / services) échoue à son tour.
-- ============================================================

-- ── 1. Colonnes manquantes sur companies ─────────────────────
ALTER TABLE companies ADD COLUMN IF NOT EXISTS owner_id UUID REFERENCES auth.users(id);
ALTER TABLE companies ADD COLUMN IF NOT EXISTS tax_name TEXT NOT NULL DEFAULT 'TVA';

-- ── 2. Statut de devis 'converted' (conversion devis → facture) ─
ALTER TYPE quote_status ADD VALUE IF NOT EXISTS 'converted';

-- ── 3. Backfill : rattacher les entreprises existantes à leur ───
--    propriétaire (l'utilisateur dont le profil pointe dessus).
UPDATE companies c
SET owner_id = p.id
FROM profiles p
WHERE p.company_id = c.id
  AND c.owner_id IS NULL;

-- ── 4. Policies RLS companies : owner peut créer / voir / gérer ─
--    On supprime d'abord TOUTES les variantes connues (anciennes
--    nommées + nouvelles) pour repartir d'un état propre.
DROP POLICY IF EXISTS "Users can view own company"   ON companies;
DROP POLICY IF EXISTS "Owners can update company"    ON companies;
DROP POLICY IF EXISTS "Users can create company"     ON companies;
DROP POLICY IF EXISTS "companies_insert"             ON companies;
DROP POLICY IF EXISTS "companies_select"             ON companies;
DROP POLICY IF EXISTS "companies_update"             ON companies;

-- INSERT : l'utilisateur crée une entreprise dont il est le propriétaire.
CREATE POLICY "companies_insert" ON companies FOR INSERT
  TO authenticated WITH CHECK (owner_id = auth.uid());

-- SELECT : il voit ses entreprises (propriétaire) + son entreprise active.
CREATE POLICY "companies_select" ON companies FOR SELECT
  TO authenticated USING (
    owner_id = auth.uid()
    OR id IN (SELECT company_id FROM profiles WHERE id = auth.uid())
  );

-- UPDATE : il modifie les entreprises dont il est propriétaire.
CREATE POLICY "companies_update" ON companies FOR UPDATE
  TO authenticated USING (owner_id = auth.uid());

-- ── 5. Vérification ──────────────────────────────────────────
SELECT c.name,
       c.tax_name,
       u.email AS proprietaire
FROM companies c
LEFT JOIN auth.users u ON u.id = c.owner_id
ORDER BY c.name;
