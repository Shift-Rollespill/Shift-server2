-- Rydder tomme bedriftskontoer i tgg_banking_accounts (2026-10-20).
-- Kjør DEL 1 først og se over listen. Kjør så DEL 2 (backup + sletting) i sin helhet.
-- Kjør på qbox_dev først hvis du vil se effekten der.
--
-- Slettes: type = 'business', saldo 0, og IKKE kontoen bedriften faktisk bruker.
-- Beholdes alltid:
--   * Den kontoen scriptene velger for hver bedrift (åpen, høyest saldo, eldst):
--     samme regel som shift_management, shift_payment og shift_nav bruker. Hvis den slettes,
--     lager scriptene bare en ny tom konto med nytt IBAN, så den beholdes selv om den står på 0.
--   * Skattekontoene tax_police, tax_ambulance og tax_nav (shift_nav/config.lua).
--   * Kontoer med lån.
-- Transaksjoner på kontoer som slettes flyttes til bedriftens gjenværende konto først, ellers ville
-- ON DELETE CASCADE slettet historikken (også motpartens linjer).
-- Startkapital gis IKKE på nytt: den styres av shift_management_economy, ikke av kontoene.

-- ============================== DEL 1: forhåndsvisning ==============================
WITH b AS (
    SELECT a.*,
           REPLACE(REPLACE(a.ownerId, 'society_', ''), 'society:', '') AS bedrift,
           ROW_NUMBER() OVER (PARTITION BY REPLACE(REPLACE(a.ownerId, 'society_', ''), 'society:', '')
                              ORDER BY a.closed ASC, a.balance DESC, a.createdAt ASC) AS rang
    FROM tgg_banking_accounts a
    WHERE a.type = 'business'
)
SELECT b.iban, b.ownerId, b.name, b.balance, b.closed, b.createdAt,
       CASE
           WHEN b.balance <> 0 THEN 'beholdes: har penger'
           WHEN b.iban IN ('tax_police', 'tax_ambulance', 'tax_nav') THEN 'beholdes: skattekonto'
           WHEN b.rang = 1 THEN 'beholdes: bedriftens aktive konto'
           WHEN EXISTS (SELECT 1 FROM tgg_banking_loans l WHERE l.accountIban = b.iban) THEN 'beholdes: har lån'
           ELSE 'SLETTES'
       END AS handling,
       (SELECT COUNT(*) FROM tgg_banking_transactions t WHERE t.toIban = b.iban OR t.fromIban = b.iban) AS transaksjoner
FROM b
ORDER BY handling DESC, b.bedrift, b.rang;

-- ============================== DEL 2: backup + sletting ==============================
-- Backup-tabellene blir liggende. Angre: se nederst.
CREATE TABLE IF NOT EXISTS backup_20261020_bank_accounts LIKE tgg_banking_accounts;
CREATE TABLE IF NOT EXISTS backup_20261020_bank_transactions LIKE tgg_banking_transactions;

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS tmp_rydd;
-- Arver kolonnetype og kollasjon fra tgg_banking_accounts (ellers "Illegal mix of collations").
CREATE TEMPORARY TABLE tmp_rydd AS SELECT iban, iban AS keep_iban FROM tgg_banking_accounts LIMIT 0;

INSERT INTO tmp_rydd (iban, keep_iban)
WITH b AS (
    SELECT a.iban, a.balance,
           REPLACE(REPLACE(a.ownerId, 'society_', ''), 'society:', '') AS bedrift,
           ROW_NUMBER() OVER (PARTITION BY REPLACE(REPLACE(a.ownerId, 'society_', ''), 'society:', '')
                              ORDER BY a.closed ASC, a.balance DESC, a.createdAt ASC) AS rang
    FROM tgg_banking_accounts a
    WHERE a.type = 'business'
)
SELECT d.iban, k.iban
FROM b d
LEFT JOIN b k ON k.bedrift = d.bedrift AND k.rang = 1
WHERE d.balance = 0
  AND d.rang > 1
  AND d.iban NOT IN ('tax_police', 'tax_ambulance', 'tax_nav')
  AND NOT EXISTS (SELECT 1 FROM tgg_banking_loans l WHERE l.accountIban = d.iban);

-- Backup av alt som berøres.
INSERT IGNORE INTO backup_20261020_bank_accounts
    SELECT a.* FROM tgg_banking_accounts a JOIN tmp_rydd r ON r.iban = a.iban;
INSERT IGNORE INTO backup_20261020_bank_transactions
    SELECT t.* FROM tgg_banking_transactions t
    WHERE t.toIban IN (SELECT iban FROM tmp_rydd) OR t.fromIban IN (SELECT iban FROM tmp_rydd);

-- Flytt historikken til bedriftens gjenværende konto, så den ikke slettes av CASCADE.
UPDATE tgg_banking_transactions t JOIN tmp_rydd r ON r.iban = t.toIban
    SET t.toIban = r.keep_iban;
UPDATE tgg_banking_transactions t JOIN tmp_rydd r ON r.iban = t.fromIban
    SET t.fromIban = r.keep_iban;

DELETE a FROM tgg_banking_accounts a JOIN tmp_rydd r ON r.iban = a.iban;

SELECT COUNT(*) AS kontoer_slettet FROM tmp_rydd;
COMMIT;

DROP TEMPORARY TABLE IF EXISTS tmp_rydd;

-- ============================== Angre (bare ved behov) ==============================
-- INSERT IGNORE INTO tgg_banking_accounts SELECT * FROM backup_20261020_bank_accounts;
-- REPLACE INTO tgg_banking_transactions SELECT * FROM backup_20261020_bank_transactions;
