-- shift_telefon - fase 1. Kjores automatisk ved oppstart, ett statement om gangen (oxmysql har
-- multipleStatements av). Alle tabeller har nokkel pa telefonnummer, ikke citizenid: dataene folger telefonen.

CREATE TABLE IF NOT EXISTS `telefon_phones` (
    `number` VARCHAR(12) NOT NULL,
    `serial` VARCHAR(20) NOT NULL,
    `first_owner` VARCHAR(50) DEFAULT NULL,
    `pin_hash` VARCHAR(64) DEFAULT NULL,
    `pin_salt` VARCHAR(16) DEFAULT NULL,
    `setup_done` TINYINT(1) NOT NULL DEFAULT 0,
    `settings` LONGTEXT DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_used` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`number`),
    UNIQUE KEY `serial` (`serial`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_notifications` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `number` VARCHAR(12) NOT NULL,
    `app` VARCHAR(24) NOT NULL,
    `kind` VARCHAR(8) NOT NULL DEFAULT 'notif',
    `title` VARCHAR(80) NOT NULL,
    `body` VARCHAR(255) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `number_created` (`number`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;

-- fase 2: kontakter, blokkerte, anrop, talepost og meldinger
CREATE TABLE IF NOT EXISTS `telefon_contacts` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` VARCHAR(12) NOT NULL,
    `name` VARCHAR(40) NOT NULL,
    `number` VARCHAR(12) NOT NULL,
    `photo` VARCHAR(512) DEFAULT NULL,
    `fav` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`),
    KEY `owner_number` (`owner`, `number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_blocked` (
    `owner` VARCHAR(12) NOT NULL,
    `number` VARCHAR(12) NOT NULL,
    PRIMARY KEY (`owner`, `number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_calls` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` VARCHAR(12) NOT NULL,
    `other` VARCHAR(120) NOT NULL,
    `kind` VARCHAR(4) NOT NULL,
    `duration` INT UNSIGNED NOT NULL DEFAULT 0,
    `hidden` TINYINT(1) NOT NULL DEFAULT 0,
    `is_group` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `owner_created` (`owner`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_voicemail` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` VARCHAR(12) NOT NULL,
    `from_number` VARCHAR(12) NOT NULL,
    `duration` INT UNSIGNED NOT NULL DEFAULT 0,
    `audio` VARCHAR(512) DEFAULT NULL,
    `is_new` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_threads` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `title` VARCHAR(80) DEFAULT NULL,
    `is_group` TINYINT(1) NOT NULL DEFAULT 0,
    `company` VARCHAR(50) DEFAULT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `company` (`company`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_thread_members` (
    `thread_id` INT UNSIGNED NOT NULL,
    `number` VARCHAR(12) NOT NULL,
    `last_read` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`thread_id`, `number`),
    KEY `number` (`number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_messages` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `thread_id` INT UNSIGNED NOT NULL,
    `sender` VARCHAR(12) NOT NULL,
    `kind` VARCHAR(10) NOT NULL DEFAULT 'text',
    `body` VARCHAR(1000) DEFAULT NULL,
    `extra` TEXT DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `thread` (`thread_id`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- fase 3: bilder, notater og kalender (alt ligger pa telefonen, ikke pa karakteren)
CREATE TABLE IF NOT EXISTS `telefon_photos` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `number` VARCHAR(12) NOT NULL,
    `url` VARCHAR(512) NOT NULL,
    `place` VARCHAR(60) DEFAULT NULL,
    `fav` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `number` (`number`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_notes` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `number` VARCHAR(12) NOT NULL,
    `title` VARCHAR(80) NOT NULL DEFAULT '',
    `body` TEXT DEFAULT NULL,
    `checklist` TEXT DEFAULT NULL,
    `images` TEXT DEFAULT NULL,
    `folder` VARCHAR(20) NOT NULL DEFAULT 'Privat',
    `pinned` TINYINT(1) NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `number` (`number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_events` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `number` VARCHAR(12) NOT NULL,
    `day` DATE NOT NULL,
    `starts` CHAR(5) NOT NULL,
    `ends` CHAR(5) DEFAULT NULL,
    `title` VARCHAR(60) NOT NULL,
    `place` VARCHAR(60) DEFAULT NULL,
    `remind` SMALLINT NOT NULL DEFAULT -1,
    `remind_at` INT UNSIGNED DEFAULT NULL,
    `color` VARCHAR(24) NOT NULL DEFAULT 'var(--acc)',
    PRIMARY KEY (`id`),
    KEY `number` (`number`, `day`),
    KEY `remind_at` (`remind_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- byttet fra lb-phone: hva som er gjort en gang (f.eks. at dataene er flyttet)
CREATE TABLE IF NOT EXISTS `telefon_meta` (
    `k` VARCHAR(40) NOT NULL,
    `v` VARCHAR(255) NOT NULL,
    PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Torget: annonser (handelen skjer ved at folk møtes)
CREATE TABLE IF NOT EXISTS `telefon_ads` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `seller` VARCHAR(12) NOT NULL,
    `seller_name` VARCHAR(60) NOT NULL,
    `title` VARCHAR(60) NOT NULL,
    `cat` VARCHAR(20) NOT NULL,
    `price` INT UNSIGNED NOT NULL DEFAULT 0,
    `place` VARCHAR(60) NOT NULL DEFAULT '',
    `description` VARCHAR(600) NOT NULL DEFAULT '',
    `images` TEXT DEFAULT NULL,
    `status` VARCHAR(10) NOT NULL DEFAULT 'aktiv',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `status` (`status`, `id`),
    KEY `seller` (`seller`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lifeinvader: kontoer (personlig per telefon, og en felles per bedrift), innlegg og alt rundt
CREATE TABLE IF NOT EXISTS `telefon_li_accounts` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` VARCHAR(12) DEFAULT NULL,
    `job` VARCHAR(50) DEFAULT NULL,
    `handle` VARCHAR(16) NOT NULL,
    `name` VARCHAR(30) NOT NULL,
    `bio` VARCHAR(160) NOT NULL DEFAULT '',
    `photo` VARCHAR(512) DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `handle` (`handle`),
    KEY `owner` (`owner`),
    KEY `job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_posts` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `account` INT UNSIGNED NOT NULL,
    `text` VARCHAR(280) NOT NULL DEFAULT '',
    `photo` VARCHAR(512) DEFAULT NULL,
    `place` VARCHAR(60) DEFAULT NULL,
    `reply_to` VARCHAR(16) DEFAULT NULL,
    `repost_of` INT UNSIGNED DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `account` (`account`, `id`),
    KEY `repost_of` (`repost_of`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_likes` (
    `account` INT UNSIGNED NOT NULL,
    `post` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`account`, `post`),
    KEY `post` (`post`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_bookmarks` (
    `account` INT UNSIGNED NOT NULL,
    `post` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`account`, `post`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_follows` (
    `follower` INT UNSIGNED NOT NULL,
    `followee` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`follower`, `followee`),
    KEY `followee` (`followee`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_hidden` (
    `account` INT UNSIGNED NOT NULL,
    `target` INT UNSIGNED NOT NULL,
    `kind` VARCHAR(5) NOT NULL,
    PRIMARY KEY (`account`, `target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telefon_li_notifs` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `account` INT UNSIGNED NOT NULL,
    `kind` VARCHAR(8) NOT NULL,
    `actor` INT UNSIGNED NOT NULL,
    `post` INT UNSIGNED DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `account` (`account`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Crypto: aksjer på BAWSAQ. Firmaene på serveren pluss Fruitcoin. Kursen følger firmaets bankkonto.
CREATE TABLE IF NOT EXISTS `telefon_stocks` (
    `sym` VARCHAR(6) NOT NULL,
    `job` VARCHAR(50) DEFAULT NULL,
    `name` VARCHAR(60) NOT NULL,
    `color` VARCHAR(9) NOT NULL DEFAULT '#9aa1a9',
    `price` DECIMAL(14,2) NOT NULL DEFAULT 10.00,
    `status` VARCHAR(10) NOT NULL DEFAULT 'ok',
    `balance` BIGINT NOT NULL DEFAULT 0,
    `listed_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_income` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `neg_since` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`sym`),
    KEY `job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kursen hvert tiende minutt (balance er firmaets saldo da, brukes til snittet og inntekten)
CREATE TABLE IF NOT EXISTS `telefon_stock_prices` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `sym` VARCHAR(6) NOT NULL,
    `price` DECIMAL(14,2) NOT NULL,
    `balance` BIGINT NOT NULL DEFAULT 0,
    `at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `sym_at` (`sym`, `at`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Endringen over for databaser der tabellen allerede finnes (kurs siste dogn for alle aksjer)
ALTER TABLE `telefon_stock_prices` ADD INDEX IF NOT EXISTS `at` (`at`);

-- Hvem som eier hva (cost er det de har betalt totalt, til snittprisen)
CREATE TABLE IF NOT EXISTS `telefon_holdings` (
    `citizenid` VARCHAR(50) NOT NULL,
    `sym` VARCHAR(6) NOT NULL,
    `qty` DECIMAL(20,6) NOT NULL DEFAULT 0,
    `cost` DECIMAL(16,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (`citizenid`, `sym`),
    KEY `sym` (`sym`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Handler: buy, sell, send, recv og konkurs
CREATE TABLE IF NOT EXISTS `telefon_trades` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `sym` VARCHAR(6) NOT NULL,
    `kind` VARCHAR(8) NOT NULL,
    `qty` DECIMAL(20,6) NOT NULL,
    `amount` BIGINT NOT NULL DEFAULT 0,
    `other` VARCHAR(60) DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `citizenid` (`citizenid`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mobilbank: fakturaer. Avsenderen er en person eller en bedrift (sender_job), mottakeren alltid en person.
CREATE TABLE IF NOT EXISTS `telefon_invoices` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `sender_cid` VARCHAR(50) DEFAULT NULL,
    `sender_name` VARCHAR(60) NOT NULL,
    `sender_job` VARCHAR(50) DEFAULT NULL,
    `sender_label` VARCHAR(60) DEFAULT NULL,
    `receiver_cid` VARCHAR(50) NOT NULL,
    `receiver_name` VARCHAR(60) NOT NULL,
    `amount` INT UNSIGNED NOT NULL,
    `description` VARCHAR(120) NOT NULL DEFAULT '',
    `due_at` TIMESTAMP NULL DEFAULT NULL,
    `status` VARCHAR(10) NOT NULL DEFAULT 'pending',
    `paid_amount` INT UNSIGNED DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `paid_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `receiver` (`receiver_cid`, `status`),
    KEY `sender` (`sender_cid`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mobilbank: kontoutskrift (alle endringer på bankkontoen). kind er in, out, card, invoice, send eller recv.
-- amount er positivt inn og negativt ut. ref er den andre personens citizenid ved overføringer.
CREATE TABLE IF NOT EXISTS `telefon_bank_tx` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `kind` VARCHAR(8) NOT NULL,
    `amount` INT NOT NULL,
    `other` VARCHAR(60) NOT NULL DEFAULT '',
    `ref` VARCHAR(50) DEFAULT NULL,
    `description` VARCHAR(120) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `citizenid` (`citizenid`, `id`),
    KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Talepost: kurven (lydnivå mens beskjeden ble spilt inn) og om den som ringte hadde skjult nummer
ALTER TABLE `telefon_voicemail` ADD COLUMN IF NOT EXISTS `levels` TEXT DEFAULT NULL;
ALTER TABLE `telefon_voicemail` ADD COLUMN IF NOT EXISTS `hidden` TINYINT(1) NOT NULL DEFAULT 0;
