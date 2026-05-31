CREATE TABLE IF NOT EXISTS `shift_invoices` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `sender_citizen_id` VARCHAR(50) DEFAULT NULL,
  `sender_name` VARCHAR(100) NOT NULL,
  `sender_type` ENUM('personal','company') NOT NULL DEFAULT 'personal',
  `sender_job` VARCHAR(50) DEFAULT NULL,
  `sender_job_label` VARCHAR(100) DEFAULT NULL,
  `receiver_citizen_id` VARCHAR(50) DEFAULT NULL,
  `receiver_name` VARCHAR(100) NOT NULL,
  `receiver_job` VARCHAR(50) DEFAULT NULL,
  `amount` INT NOT NULL,
  `description` TEXT DEFAULT NULL,
  `status` ENUM('pending','paid','declined','expired') NOT NULL DEFAULT 'pending',
  `due_date` DATETIME DEFAULT NULL,
  `late_fee` TINYINT(1) NOT NULL DEFAULT 0,
  `recurring` TINYINT(1) NOT NULL DEFAULT 0,
  `recurring_days` INT DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sender` (`sender_citizen_id`),
  KEY `idx_receiver` (`receiver_citizen_id`),
  KEY `idx_sender_job` (`sender_job`),
  KEY `idx_receiver_job` (`receiver_job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_company_accounts` (
  `job` VARCHAR(50) NOT NULL,
  `balance` BIGINT NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_transactions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `citizen_id` VARCHAR(50) DEFAULT NULL,
  `job` VARCHAR(50) DEFAULT NULL,
  `type` ENUM('send','receive','invoice_sent','invoice_paid') NOT NULL,
  `amount` INT NOT NULL,
  `description` TEXT DEFAULT NULL,
  `other_party` VARCHAR(100) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_citizen` (`citizen_id`),
  KEY `idx_job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shift_player_settings` (
  `citizenid` VARCHAR(50) NOT NULL,
  `identity` ENUM('personal','company') NOT NULL DEFAULT 'personal',
  PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Migration: add recurring_days if upgrading from earlier version
ALTER TABLE `shift_invoices` ADD COLUMN IF NOT EXISTS `recurring_days` INT DEFAULT NULL AFTER `recurring`;
