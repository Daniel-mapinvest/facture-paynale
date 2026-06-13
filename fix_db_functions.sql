-- ============================================================
-- PAYNALA FACTURE — Fonctions RPC + policies storage manquantes
-- À exécuter dans Supabase → SQL Editor (projet utntpfgomblvurgdeqxn).
-- Idempotent (CREATE OR REPLACE / DROP IF EXISTS).
--
-- 1. Fonctions absentes de la base appelées par le code :
--    • convert_quote_to_invoice(p_quote_id)  → conversion devis → facture
--    • get_top_clients(p_company_id, p_limit) → top clients du dashboard
--      (la 2e a un repli côté client, mais on la crée pour la performance.)
-- 2. Policies storage UPDATE/DELETE manquantes : sans elles, REMPLACER
--    un logo / une signature / un cachet (upsert sur un fichier existant)
--    échoue avec « row violates row-level security policy ».
-- ============================================================

-- ── 1. Conversion devis → facture ────────────────────────────
CREATE OR REPLACE FUNCTION convert_quote_to_invoice(p_quote_id UUID)
RETURNS UUID AS $$
DECLARE
    q              quotes%ROWTYPE;
    v_company      companies%ROWTYPE;
    v_invoice_id   UUID := uuid_generate_v4();
    v_invoice_num  TEXT;
    v_due          DATE;
BEGIN
    -- Charger le devis et vérifier qu'il appartient à l'entreprise de l'appelant.
    SELECT * INTO q FROM quotes WHERE id = p_quote_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Devis introuvable';
    END IF;
    IF q.company_id <> get_user_company_id() THEN
        RAISE EXCEPTION 'Accès refusé à ce devis';
    END IF;
    IF q.converted_to_invoice_id IS NOT NULL THEN
        RAISE EXCEPTION 'Ce devis a déjà été converti en facture';
    END IF;

    SELECT * INTO v_company FROM companies WHERE id = q.company_id;
    v_invoice_num := generate_invoice_number(q.company_id);
    v_due := CURRENT_DATE + COALESCE(v_company.default_payment_terms, 30);

    -- Créer la facture à partir du devis.
    INSERT INTO invoices (
        id, company_id, client_id, quote_id, invoice_number, status,
        issue_date, due_date, subtotal, total_tax, total_discount, total_amount,
        global_discount_percent, global_discount_amount,
        amount_paid, amount_due, notes, terms, created_by
    ) VALUES (
        v_invoice_id, q.company_id, q.client_id, q.id, v_invoice_num, 'draft',
        CURRENT_DATE, v_due, q.subtotal, q.total_tax, q.total_discount, q.total_amount,
        q.global_discount_percent, q.global_discount_amount,
        0, q.total_amount, q.notes, q.terms, auth.uid()
    );

    -- Copier les lignes du devis vers la facture.
    INSERT INTO invoice_items (
        invoice_id, catalog_item_id, description, quantity, unit_price, unit,
        tax_rate, discount_percent, discount_amount, line_total, sort_order
    )
    SELECT v_invoice_id, catalog_item_id, description, quantity, unit_price, unit,
           tax_rate, discount_percent, discount_amount, line_total, sort_order
    FROM quote_items WHERE quote_id = q.id;

    -- Marquer le devis comme converti.
    UPDATE quotes
       SET status = 'converted', converted_to_invoice_id = v_invoice_id
     WHERE id = q.id;

    RETURN v_invoice_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 2. Top clients du dashboard ──────────────────────────────
CREATE OR REPLACE FUNCTION get_top_clients(p_company_id UUID, p_limit INT DEFAULT 5)
RETURNS TABLE (
    client_id     UUID,
    name          TEXT,
    total_revenue NUMERIC,
    invoice_count BIGINT
) AS $$
BEGIN
    -- Garde : on ne renvoie que les données de l'entreprise de l'appelant.
    IF p_company_id <> get_user_company_id() THEN
        RETURN;
    END IF;

    RETURN QUERY
    SELECT c.id,
           c.name,
           COALESCE(SUM(i.total_amount), 0)::NUMERIC AS total_revenue,
           COUNT(i.id)::BIGINT AS invoice_count
    FROM clients c
    JOIN invoices i ON i.client_id = c.id AND i.status <> 'cancelled'
    WHERE c.company_id = p_company_id
    GROUP BY c.id, c.name
    ORDER BY total_revenue DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 3. Policies storage : remplacer (UPDATE) et supprimer (DELETE) ─
--    un asset d'entreprise. L'app upload en upsert vers
--    company-assets/<company_id>/logo|signature|stamp.<ext>.
DROP POLICY IF EXISTS "Company members can update assets" ON storage.objects;
DROP POLICY IF EXISTS "Company members can delete assets" ON storage.objects;

CREATE POLICY "Company members can update assets" ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'company-assets'
           AND (storage.foldername(name))[1] = get_user_company_id()::TEXT)
    WITH CHECK (bucket_id = 'company-assets'
           AND (storage.foldername(name))[1] = get_user_company_id()::TEXT);

CREATE POLICY "Company members can delete assets" ON storage.objects FOR DELETE
    TO authenticated
    USING (bucket_id = 'company-assets'
           AND (storage.foldername(name))[1] = get_user_company_id()::TEXT);
