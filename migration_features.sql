-- ============================================================
-- PAYNALA FACTURE — Nouvelles fonctionnalités
-- À exécuter dans Supabase → SQL Editor (projet utntpfgomblvurgdeqxn).
-- Idempotent (IF NOT EXISTS / OR REPLACE / DROP IF EXISTS).
--
-- 1. Collaborateurs : table d'invitations + policies équipe + auto-liaison
-- 2. Bons de livraison / commande : tables documents + numérotation
-- (L'export CSV et la duplication n'ont besoin d'aucune migration.)
-- ============================================================

-- ════════════════════════════════════════════════════════════
-- 1. COLLABORATEURS
-- ════════════════════════════════════════════════════════════

-- 1.a — Table des invitations
CREATE TABLE IF NOT EXISTS invitations (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id  UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  email       TEXT NOT NULL,
  role        user_role DEFAULT 'collaborator',
  status      TEXT NOT NULL DEFAULT 'pending', -- pending | accepted | revoked
  invited_by  UUID REFERENCES profiles(id),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  accepted_at TIMESTAMPTZ,
  UNIQUE (company_id, email)
);

ALTER TABLE invitations ENABLE ROW LEVEL SECURITY;

-- Seul le propriétaire de l'entreprise gère ses invitations.
DROP POLICY IF EXISTS "invitations_owner_all" ON invitations;
CREATE POLICY "invitations_owner_all" ON invitations FOR ALL
  TO authenticated
  USING (company_id IN (SELECT id FROM companies WHERE owner_id = auth.uid()))
  WITH CHECK (company_id IN (SELECT id FROM companies WHERE owner_id = auth.uid()));

-- 1.b — Le propriétaire peut voir / gérer les profils membres de son entreprise
DROP POLICY IF EXISTS "profiles_select_members" ON profiles;
CREATE POLICY "profiles_select_members" ON profiles FOR SELECT
  TO authenticated
  USING (company_id IN (SELECT id FROM companies WHERE owner_id = auth.uid()));

DROP POLICY IF EXISTS "profiles_update_members" ON profiles;
CREATE POLICY "profiles_update_members" ON profiles FOR UPDATE
  TO authenticated
  USING (company_id IN (SELECT id FROM companies WHERE owner_id = auth.uid()));

-- 1.c — Auto-liaison : à la création du profil (signup), si une invitation
-- en attente correspond à l'e-mail, on rattache le profil à l'entreprise.
CREATE OR REPLACE FUNCTION link_invitation_on_profile()
RETURNS TRIGGER AS $$
DECLARE inv RECORD;
BEGIN
  SELECT * INTO inv
    FROM invitations
   WHERE lower(email) = lower(NEW.email)
     AND status = 'pending'
   ORDER BY created_at DESC
   LIMIT 1;

  IF FOUND THEN
    UPDATE profiles
       SET company_id = inv.company_id,
           role = inv.role,
           onboarding_completed = TRUE
     WHERE id = NEW.id;

    UPDATE invitations
       SET status = 'accepted', accepted_at = NOW()
     WHERE id = inv.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_link_invitation ON profiles;
CREATE TRIGGER trg_link_invitation
  AFTER INSERT ON profiles
  FOR EACH ROW EXECUTE FUNCTION link_invitation_on_profile();

-- ════════════════════════════════════════════════════════════
-- 2. BONS DE LIVRAISON / BONS DE COMMANDE (documents)
-- ════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS documents (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id   UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  client_id    UUID NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
  kind         TEXT NOT NULL,                 -- 'delivery_note' | 'purchase_order'
  document_number TEXT NOT NULL,
  status       TEXT NOT NULL DEFAULT 'draft', -- draft|sent|completed|cancelled
  issue_date   DATE NOT NULL DEFAULT CURRENT_DATE,
  due_date     DATE,
  subtotal     NUMERIC(15,2) DEFAULT 0,
  total_tax    NUMERIC(15,2) DEFAULT 0,
  total_discount NUMERIC(15,2) DEFAULT 0,
  total_amount NUMERIC(15,2) DEFAULT 0,
  global_discount_percent NUMERIC(5,2) DEFAULT 0,
  global_discount_amount  NUMERIC(15,2) DEFAULT 0,
  notes        TEXT,
  terms        TEXT,
  created_by   UUID REFERENCES profiles(id),
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  updated_at   TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (company_id, document_number)
);

CREATE INDEX IF NOT EXISTS idx_documents_company_kind
  ON documents(company_id, kind);

CREATE TABLE IF NOT EXISTS document_items (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  document_id  UUID NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
  catalog_item_id UUID REFERENCES catalog_items(id) ON DELETE SET NULL,
  description  TEXT NOT NULL,
  quantity     NUMERIC(10,2) NOT NULL DEFAULT 1,
  unit_price   NUMERIC(15,2) NOT NULL DEFAULT 0,
  unit         TEXT DEFAULT 'unité',
  tax_rate     NUMERIC(5,2) DEFAULT 0,
  discount_percent NUMERIC(5,2) DEFAULT 0,
  discount_amount  NUMERIC(15,2) DEFAULT 0,
  line_total   NUMERIC(15,2) DEFAULT 0,
  sort_order   INTEGER DEFAULT 0,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_document_items_document
  ON document_items(document_id);

-- Compteurs de numérotation par entreprise et par type.
CREATE TABLE IF NOT EXISTS document_counters (
  company_id  UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  kind        TEXT NOT NULL,
  next_number INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (company_id, kind)
);

-- RLS : tout est scopé sur l'entreprise active.
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_counters ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "documents_all" ON documents;
CREATE POLICY "documents_all" ON documents FOR ALL
  TO authenticated
  USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

DROP POLICY IF EXISTS "document_items_all" ON document_items;
CREATE POLICY "document_items_all" ON document_items FOR ALL
  TO authenticated
  USING (document_id IN (SELECT id FROM documents WHERE company_id = get_user_company_id()))
  WITH CHECK (document_id IN (SELECT id FROM documents WHERE company_id = get_user_company_id()));

DROP POLICY IF EXISTS "document_counters_all" ON document_counters;
CREATE POLICY "document_counters_all" ON document_counters FOR ALL
  TO authenticated
  USING (company_id = get_user_company_id())
  WITH CHECK (company_id = get_user_company_id());

-- updated_at automatique (réutilise la fonction existante).
DROP TRIGGER IF EXISTS trg_documents_updated ON documents;
CREATE TRIGGER trg_documents_updated
  BEFORE UPDATE ON documents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Numérotation : BL-00001 / BC-00001, séquence par entreprise et type.
CREATE OR REPLACE FUNCTION generate_document_number(p_company_id UUID, p_kind TEXT)
RETURNS TEXT AS $$
DECLARE
  v_prefix TEXT;
  v_num INTEGER;
BEGIN
  IF p_company_id <> get_user_company_id() THEN
    RAISE EXCEPTION 'Accès refusé';
  END IF;

  v_prefix := CASE p_kind
                WHEN 'delivery_note'  THEN 'BL'
                WHEN 'purchase_order' THEN 'BC'
                ELSE 'DOC'
              END;

  INSERT INTO document_counters (company_id, kind, next_number)
       VALUES (p_company_id, p_kind, 1)
  ON CONFLICT (company_id, kind) DO NOTHING;

  UPDATE document_counters
     SET next_number = next_number + 1
   WHERE company_id = p_company_id AND kind = p_kind
   RETURNING next_number - 1 INTO v_num;

  RETURN v_prefix || '-' || LPAD(v_num::TEXT, 5, '0');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
