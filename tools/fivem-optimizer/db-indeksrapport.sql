-- fxopt: lesende indeksrapport. Endrer ingenting (bare SELECT mot information_schema).
-- Kjør i HeidiSQL med riktig database valgt (qbox_dev for dev, qbox_24f80a for prod),
-- og lim inn resultatet fra alle tre spørringene tilbake til Claude.

-- 1) Største tabeller (rader og størrelse)
SELECT TABLE_NAME, TABLE_ROWS, ROUND(DATA_LENGTH / 1048576, 1) AS data_mb, ROUND(INDEX_LENGTH / 1048576, 1) AS index_mb, ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY DATA_LENGTH + INDEX_LENGTH DESC
LIMIT 40;

-- 2) Tabeller uten PRIMARY KEY (gir tregere oppslag og kan gi duplikater)
SELECT t.TABLE_NAME, t.TABLE_ROWS
FROM information_schema.TABLES t
LEFT JOIN information_schema.TABLE_CONSTRAINTS c
  ON c.TABLE_SCHEMA = t.TABLE_SCHEMA AND c.TABLE_NAME = t.TABLE_NAME AND c.CONSTRAINT_TYPE = 'PRIMARY KEY'
WHERE t.TABLE_SCHEMA = DATABASE() AND t.TABLE_TYPE = 'BASE TABLE' AND c.CONSTRAINT_NAME IS NULL
ORDER BY t.TABLE_ROWS DESC;

-- 3) Kolonner som brukes i WHERE i aktive scripts: finnes det en indeks som STARTER med kolonnen?
--    indeks = NULL betyr full tabellskanning ved hvert oppslag. Bare et problem når tabellen er stor
--    og spørringen kjøres ofte, så se på rows sammen med svaret.
SELECT k.t AS tabell, k.c AS kolonne, k.brukt_av, tb.TABLE_ROWS AS rows_ca,
       GROUP_CONCAT(DISTINCT s.INDEX_NAME) AS indeks
FROM (
              SELECT 'players' t, 'citizenid' c, 'qbx_core + mange' brukt_av
    UNION ALL SELECT 'players', 'license', 'qbx_core (innlogging)'
    UNION ALL SELECT 'players', 'job', 'shift_management'
    UNION ALL SELECT 'players', 'gang', 'shift_management'
    UNION ALL SELECT 'player_vehicles', 'citizenid', 'shift_vehicles, shift_telefon, shift_bilkjop'
    UNION ALL SELECT 'player_vehicles', 'plate', 'shift_vehicles, shift_chop, shift_customs, shift_bilutleie'
    UNION ALL SELECT 'player_groups', 'group', 'qbx_core'
    UNION ALL SELECT 'player_outfits', 'citizenid', 'illenium-appearance'
    UNION ALL SELECT 'phone_phones', 'owner_id', 'shift_nav, shift_moneywash, shift_bilkjop'
    UNION ALL SELECT 'phone_phones', 'phone_number', 'shift_telefon'
    UNION ALL SELECT 'properties', 'owner', 'shift_properties'
    UNION ALL SELECT 'tgg_banking_accounts', 'ownerId', 'shift_payment, shift_management, shift_nav'
    UNION ALL SELECT 'tgg_banking_transactions', 'toIban', 'shift_nav, bank-apper'
    UNION ALL SELECT 'tgg_banking_transactions', 'fromIban', 'shift_nav, bank-apper'
    UNION ALL SELECT 'shift_payment_products', 'job', 'shift_payment'
    UNION ALL SELECT 'shift_payment_orders', 'job', 'shift_payment'
    UNION ALL SELECT 'lbtablet_mdt_jail', 'remaining_time', 'lb-tablet'
    UNION ALL SELECT 'telefon_messages', 'thread_id', 'shift_telefon'
    UNION ALL SELECT 'telefon_bank_tx', 'citizenid', 'shift_telefon'
    UNION ALL SELECT 'telefon_invoices', 'receiver_cid', 'shift_telefon'
    UNION ALL SELECT 'telefon_invoices', 'sender_cid', 'shift_telefon'
    UNION ALL SELECT 'telefon_li_posts', 'account', 'shift_telefon'
    UNION ALL SELECT 'telefon_li_posts', 'created_at', 'shift_telefon'
    UNION ALL SELECT 'telefon_notifications', 'created_at', 'shift_telefon'
    UNION ALL SELECT 'telefon_contacts', 'owner', 'shift_telefon'
    UNION ALL SELECT 'telefon_voicemail', 'owner', 'shift_telefon'
    UNION ALL SELECT 'telefon_phones', 'number', 'shift_telefon'
    UNION ALL SELECT 'telefon_photos', 'number', 'shift_telefon'
    UNION ALL SELECT 'telefon_trades', 'citizenid', 'shift_telefon'
    UNION ALL SELECT 'scenes', 'date_deletion', 'shift_scenes'
) k
LEFT JOIN information_schema.TABLES tb ON tb.TABLE_SCHEMA = DATABASE() AND tb.TABLE_NAME = k.t
LEFT JOIN information_schema.STATISTICS s
  ON s.TABLE_SCHEMA = DATABASE() AND s.TABLE_NAME = k.t AND s.COLUMN_NAME = k.c AND s.SEQ_IN_INDEX = 1
GROUP BY k.t, k.c, k.brukt_av, tb.TABLE_ROWS
ORDER BY (GROUP_CONCAT(DISTINCT s.INDEX_NAME) IS NULL) DESC, tb.TABLE_ROWS DESC;
