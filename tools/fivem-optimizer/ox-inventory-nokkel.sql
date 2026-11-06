-- ox_inventory lagrer stasher med "INSERT ... ON DUPLICATE KEY UPDATE" og trenger UNIQUE KEY (owner, name).
-- Dumpen 18.10. mistet nøkler på mange tabeller. Mangler denne, lager hver lagring en NY rad,
-- og stashen kan vise gammelt innhold.

-- ============================== DEL 1: sjekk ==============================
-- Finnes nøkkelen? (Tomt resultat = mangler.)
SELECT INDEX_NAME, COLUMN_NAME, NON_UNIQUE FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ox_inventory';
-- Duplikater (bør være tomt):
SELECT owner, name, COUNT(*) AS rader, MAX(lastupdated) AS nyeste
FROM ox_inventory GROUP BY owner, name HAVING COUNT(*) > 1;

-- ============================== DEL 2: fiks (bare hvis nøkkelen mangler) ==============================
-- Ta serveren ned eller kjør når ingen er inne. Beholder den nyeste raden per (owner, name).
CREATE TABLE backup_20261020_ox_inventory AS SELECT * FROM ox_inventory;

START TRANSACTION;
CREATE TEMPORARY TABLE tmp_inv AS
    SELECT owner, name, data, lastupdated FROM (
        SELECT i.*, ROW_NUMBER() OVER (PARTITION BY i.owner, i.name ORDER BY i.lastupdated DESC) AS rn
        FROM ox_inventory i
    ) x WHERE x.rn = 1;
DELETE FROM ox_inventory;
INSERT INTO ox_inventory (owner, name, data, lastupdated) SELECT owner, name, data, lastupdated FROM tmp_inv;
COMMIT;
DROP TEMPORARY TABLE tmp_inv;

ALTER TABLE ox_inventory ADD UNIQUE KEY `owner` (`owner`, `name`);

-- Angre: DELETE FROM ox_inventory; INSERT INTO ox_inventory SELECT * FROM backup_20261020_ox_inventory;
