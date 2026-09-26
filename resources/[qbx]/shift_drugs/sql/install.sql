-- shift_drugs database schema
-- Importer denne én gang mot samme database som resten av serveren bruker.

CREATE TABLE IF NOT EXISTS `shift_drugs_coca_plots` (
    `plot_id` VARCHAR(50) NOT NULL,
    `depleted_at` INT UNSIGNED NOT NULL DEFAULT 0,
    `picks_since_respawn` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`plot_id`)
);

CREATE TABLE IF NOT EXISTS `shift_drugs_weed_plants` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner_citizenid` VARCHAR(50) NOT NULL,
    `coord_x` FLOAT NOT NULL,
    `coord_y` FLOAT NOT NULL,
    `coord_z` FLOAT NOT NULL,
    `gender` ENUM('male', 'female') NOT NULL,
    `planted_at` INT UNSIGNED NOT NULL,
    `last_watered_at` INT UNSIGNED NOT NULL,
    `last_fertilized_at` INT UNSIGNED NOT NULL,
    `last_health_check_at` INT UNSIGNED NOT NULL,
    `health` FLOAT NOT NULL DEFAULT 100,
    `pollinated` TINYINT(1) NOT NULL DEFAULT 0,
    `dead` TINYINT(1) NOT NULL DEFAULT 0,
    `died_at` INT UNSIGNED NULL DEFAULT NULL,
    `burning_started_at` INT UNSIGNED NULL DEFAULT NULL,
    `burn_duration_seconds` INT UNSIGNED NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_owner` (`owner_citizenid`)
);

CREATE TABLE IF NOT EXISTS `shift_drugs_nicotine` (
    `citizenid` VARCHAR(50) NOT NULL,
    `level` FLOAT NOT NULL DEFAULT 0,
    `dependency` FLOAT NOT NULL DEFAULT 0,
    `is_addicted` TINYINT(1) NOT NULL DEFAULT 0,
    `last_use` INT UNSIGNED NOT NULL DEFAULT 0,
    `last_decay` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`citizenid`)
);
