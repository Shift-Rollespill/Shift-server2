-- shift_accesscard: kjores automatisk ved oppstart (server/main.lua), samme monster som
-- ox_doorlock sin egen sql/ox_doorlock.sql. Idempotent - trygt a kjore pa nytt.

-- Ansattprofil: siste lagrede bilde per citizenid. Brukes til a fylle nye kort automatisk
-- nar spilleren ikke tar et nytt bilde.
CREATE TABLE IF NOT EXISTS `shift_accesscard_profiles` (
    `citizenid` VARCHAR(50) NOT NULL,
    `latest_photo_url` VARCHAR(500) NOT NULL,
    `photo_updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `service_number` VARCHAR(4) NULL,
    PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tjenestenummeret (bokstav + 3 sifre, f.eks. "A243") er en permanent, personlig identitet - ikke
-- knyttet til ett enkelt kort - og ma derfor vaere unikt pa tvers av ALLE ansatte. Kolonnen finnes
-- allerede i CREATE TABLE-en over for nye installasjoner. ALTER-ene under er kun for a legge den
-- til pa servere som satte opp shift_accesscard for dette feltet fantes (MariaDB stotter
-- IF NOT EXISTS her, sa dette er trygt a kjore pa nytt hver oppstart).
-- NB: ingen semikolon-tegn er lov inni disse kommentarene - server/main.lua splitter denne filen
-- pa rene semikolon-tegn (naiv splitting, forstar ikke SQL-kommentarer), sa ett slikt tegn her
-- ville kutte setningen midt i og sende resten som en ugyldig spørring (skjedde faktisk her for).
ALTER TABLE `shift_accesscard_profiles`
    ADD COLUMN IF NOT EXISTS `service_number` VARCHAR(4) NULL;

ALTER TABLE `shift_accesscard_profiles`
    ADD UNIQUE KEY IF NOT EXISTS `uq_accesscard_service_number` (`service_number`);

-- `unit` (Kripos, Patalemyndigheten, Utrykningspolitiet, Politihogskolen osv.) er en frivillig,
-- konfigurerbar under-avdeling pa samme niva som Config.AccessLevels - se Config.Departments i
-- config/shared.lua. Kolonnen finnes allerede i CREATE TABLE-en over for nye installasjoner -
-- ALTER under er kun for eksisterende servere.


-- Kortene. Databasen er alltid fasit - item-metadata er kun kosmetisk visning.
CREATE TABLE IF NOT EXISTS `shift_accesscard_cards` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `serial_number` VARCHAR(32) NOT NULL,
    `owner_citizenid` VARCHAR(50) NOT NULL,
    `department` VARCHAR(50) NOT NULL,
    `job_name` VARCHAR(50) NOT NULL,
    `unit` VARCHAR(50) NULL,
    `access_level` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `permissions` JSON NULL,
    `photo_snapshot_url` VARCHAR(500) NOT NULL,
    `first_name` VARCHAR(50) NOT NULL,
    `last_name` VARCHAR(50) NOT NULL,
    `rank_label` VARCHAR(50) NOT NULL,
    `status` ENUM('active','inactive','expired') NOT NULL DEFAULT 'active',
    `deactivation_reason` ENUM(
        'LOST','STOLEN','REPLACED','EMPLOYMENT_TERMINATED','DAMAGED','SECURITY_INCIDENT','OTHER'
    ) NULL,
    `issued_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `issued_by` VARCHAR(50) NOT NULL,
    `expires_at` DATETIME NULL,
    `deactivated_at` DATETIME NULL,
    `deactivated_by` VARCHAR(50) NULL,
    `reactivated_at` DATETIME NULL,
    `reactivated_by` VARCHAR(50) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_accesscard_serial` (`serial_number`),
    KEY `idx_accesscard_owner` (`owner_citizenid`),
    KEY `idx_accesscard_status` (`status`),
    KEY `idx_accesscard_department` (`department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `shift_accesscard_cards`
    ADD COLUMN IF NOT EXISTS `unit` VARCHAR(50) NULL;

-- Dor-krav: kobler en ox_doorlock-dor (id) til hvilken avdeling/enhet/permission som kreves.
-- Holdes bevisst UTENFOR ox_doorlock sin egen JSON-blob (den strippes ved neste dor-redigering).
-- En dor kan ha flere rader (f.eks. bade politi OG ambulanse har tilgang til samme dor).
-- `min_unit` (nullable) er en valgfri MINSTE enhet ("avdeling" i UI-en, f.eks. "patrulje") -
-- REKKEFOLGEN pa Config.Departments[dept].units ER hierarkiet (forste = lavest), sa en dor krevd
-- til laveste enhet er i praksis apen for ALLE enheter i etaten. Se server/doorhook.lua sin
-- unitRank(). NULL = ingen enhets-krav (kun etat + evt. permission avgjor, som for).
CREATE TABLE IF NOT EXISTS `shift_accesscard_doors` (
    `doorlock_id` INT UNSIGNED NOT NULL,
    `department` VARCHAR(50) NOT NULL,
    `min_access_level` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `min_unit` VARCHAR(50) NULL,
    `required_permission` VARCHAR(50) NULL,
    `label` VARCHAR(100) NULL,
    PRIMARY KEY (`doorlock_id`, `department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kolonnen finnes allerede i CREATE TABLE-en over for nye installasjoner - ALTER under er kun
-- for eksisterende servere som satte opp shift_accesscard for dette feltet fantes.
ALTER TABLE `shift_accesscard_doors`
    ADD COLUMN IF NOT EXISTS `min_unit` VARCHAR(50) NULL;

-- Handlingslogg: bilde tatt, kort utstedt/deaktivert/reaktivert/utlopt, tilgang godkjent/avslatt.
CREATE TABLE IF NOT EXISTS `shift_accesscard_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `event_type` VARCHAR(30) NOT NULL,
    `actor_citizenid` VARCHAR(50) NULL,
    `target_citizenid` VARCHAR(50) NULL,
    `serial_number` VARCHAR(32) NULL,
    `door_id` INT UNSIGNED NULL,
    `reason` VARCHAR(100) NULL,
    `details` JSON NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_accesscard_log_event` (`event_type`),
    KEY `idx_accesscard_log_target` (`target_citizenid`),
    KEY `idx_accesscard_log_serial` (`serial_number`),
    KEY `idx_accesscard_log_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
