CREATE TABLE IF NOT EXISTS `shift_moneywash_profiles` (
    `citizenid` VARCHAR(64) NOT NULL,
    `heat` INT NOT NULL DEFAULT 0,
    `reputation` INT NOT NULL DEFAULT 0,
    `cooldown_until` INT NOT NULL DEFAULT 0,
    `updated_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_moneywash_washes` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `owner_citizenid` VARCHAR(64) NOT NULL,
    `owner_name` VARCHAR(128) NOT NULL DEFAULT '',
    `contact_number` VARCHAR(16) NOT NULL DEFAULT '',
    `contact_name` VARCHAR(128) NOT NULL DEFAULT '',
    `washer_type` VARCHAR(32) NOT NULL,
    `amount_dirty` INT NOT NULL,
    `amount_clean` INT NOT NULL,
    `tax_rate` INT NOT NULL,
    `status` VARCHAR(32) NOT NULL DEFAULT 'pending',
    `stash_coords` LONGTEXT NULL,
    `area_coords` LONGTEXT NULL,
    `radius` FLOAT NOT NULL DEFAULT 250,
    `ready_at` INT NOT NULL,
    `expires_at` INT NOT NULL,
    `claimed_by` VARCHAR(64) NULL,
    `robbed_by` VARCHAR(64) NULL,
    `event_state` LONGTEXT NULL,
    `created_at` INT NOT NULL,
    `updated_at` INT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_owner_status` (`owner_citizenid`, `status`),
    KEY `idx_status_ready` (`status`, `ready_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_moneywash_contacts` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `phone_number` VARCHAR(16) NOT NULL,
    `display_number` VARCHAR(16) NOT NULL,
    `contact_name` VARCHAR(128) NOT NULL,
    `status` VARCHAR(32) NOT NULL DEFAULT 'active',
    `traceable` TINYINT(1) NOT NULL DEFAULT 1,
    `reason` VARCHAR(64) NOT NULL DEFAULT 'auto',
    `burned_at` INT NOT NULL DEFAULT 0,
    `created_at` INT NOT NULL DEFAULT 0,
    `updated_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_phone_number` (`phone_number`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_moneywash_logs` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(64) NULL,
    `action` VARCHAR(64) NOT NULL,
    `amount` INT NOT NULL DEFAULT 0,
    `metadata` LONGTEXT NULL,
    `created_at` INT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_citizenid` (`citizenid`),
    KEY `idx_action` (`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
