-- Kjøres én gang. Legger til to kolonner på lb-tablet sin forelegg-katalog,
-- og oppretter tabellene som fører prikk-historikk med utløpsdato.

ALTER TABLE lbtablet_mdt_catalog_items
    ADD COLUMN license_points TINYINT UNSIGNED DEFAULT NULL AFTER jail,
    ADD COLUMN revokes_license VARCHAR(50) DEFAULT NULL AFTER license_points;

CREATE TABLE IF NOT EXISTS shift_license_points (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    citizenid VARCHAR(50) NOT NULL,
    license VARCHAR(50) NOT NULL DEFAULT 'forerkort',
    points TINYINT UNSIGNED NOT NULL,

    report_id INT UNSIGNED DEFAULT NULL,
    charge_id INT UNSIGNED DEFAULT NULL,

    issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME NOT NULL,

    INDEX idx_citizenid_license (citizenid, license),
    INDEX idx_expires_at (expires_at)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Dedup-sporing: hindrer at samme forelegg-linje gir prikker/inndragning flere ganger.
CREATE TABLE IF NOT EXISTS shift_license_points_processed (
    report_id INT UNSIGNED NOT NULL,
    involved VARCHAR(100) NOT NULL,
    charge_id INT UNSIGNED NOT NULL,

    PRIMARY KEY (report_id, involved, charge_id)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Sett prikk-verdi (2 eller 3) på fartsovertredelsene som ifølge Riksadvokatens satser
-- faktisk gir prikkbelastning (16 km/t over og mer).
UPDATE lbtablet_mdt_catalog_items SET license_points = 2 WHERE title IN (
    'Fartsovertredelse 16-20 km/t over (70-sone)',
    'Fartsovertredelse 16-20 km/t over (90-sone)',
    'Fartsovertredelse 16-20 km/t over (120-sone)'
);

UPDATE lbtablet_mdt_catalog_items SET license_points = 3 WHERE title IN (
    'Fartsovertredelse 21-25 km/t over (70-sone)',
    'Fartsovertredelse 21-25 km/t over (90-sone)',
    'Fartsovertredelse 21-25 km/t over (120-sone)',
    'Fartsovertredelse 26-30 km/t over (70-sone)',
    'Fartsovertredelse 26-30 km/t over (90-sone)',
    'Fartsovertredelse 26-30 km/t over (120-sone)',
    'Fartsovertredelse 31-35 km/t over (70-sone)',
    'Fartsovertredelse 31-35 km/t over (90-sone)',
    'Fartsovertredelse 31-35 km/t over (120-sone)',
    'Fartsovertredelse 36-40 km/t over (90-sone/motorvei)',
    'Fartsovertredelse 36-40 km/t over (120-sone)'
);

-- De grove/svært grove fartsovertredelsene inndrar førerkortet direkte (ikke bare prikker),
-- akkurat som i virkeligheten.
UPDATE lbtablet_mdt_catalog_items SET revokes_license = 'forerkort' WHERE title IN (
    'Grov fartsovertredelse, over 120 km/t (70-sone)',
    'Svært grov fartsovertredelse, over 125 km/t (70-sone)',
    'Grov fartsovertredelse, over 142 km/t (90-sone)',
    'Svært grov fartsovertredelse, over 150 km/t (90-sone)',
    'Grov fartsovertredelse, over ca. 170 km/t (120-sone)',
    'Svært grov fartsovertredelse, over ca. 180 km/t (120-sone)'
);
