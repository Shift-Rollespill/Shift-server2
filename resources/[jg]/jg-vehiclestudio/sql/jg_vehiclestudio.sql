-- jg-vehiclestudio database schema
-- This file is the source of truth for automatic database setup and manual installs.

CREATE TABLE IF NOT EXISTS `jg_vehiclestudio_vehicles` (
  `spawn_code` varchar(64) NOT NULL,
  `model_hash` int unsigned NOT NULL DEFAULT 0,
  `added_at` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`spawn_code`),
  KEY `idx_model_hash` (`model_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `jg_vehiclestudio_images` (
  `spawn_code` varchar(64) NOT NULL,
  `image_id` varchar(64) NOT NULL,
  `format` varchar(16) NOT NULL,
  `size` int unsigned NOT NULL DEFAULT 0,
  `updated_at` double NOT NULL DEFAULT 0,
  `path` text NULL,
  `storage_key` text NULL,
  `url` text NULL,
  PRIMARY KEY (`spawn_code`, `image_id`),
  KEY `idx_spawn_code` (`spawn_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `jg_vehiclestudio_presets` (
  `id` varchar(64) NOT NULL,
  `name` varchar(80) NOT NULL,
  `data` longtext NOT NULL,
  `created_at` double NOT NULL DEFAULT 0,
  `updated_at` double NOT NULL DEFAULT 0,
  `thumbnail_updated_at` double NOT NULL DEFAULT 0,
  `output_size` longtext NULL,
  `transparent_background` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_updated_at` (`updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `jg_vehiclestudio_settings` (
  `setting_key` varchar(64) NOT NULL,
  `data` longtext NOT NULL,
  `updated_at` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
