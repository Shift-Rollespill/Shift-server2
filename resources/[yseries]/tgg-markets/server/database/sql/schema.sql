CREATE TABLE
    IF NOT EXISTS `tgg_markets_accounts` (
        `username` VARCHAR(20) NOT NULL,
        `display_name` VARCHAR(30) NOT NULL,
        `password` VARCHAR(100) NOT NULL,
        `email` VARCHAR(100) DEFAULT NULL,
        `profile_image` VARCHAR(4096) DEFAULT NULL,
        `verified` BOOLEAN DEFAULT FALSE,
        `two_factor_enabled` BOOLEAN DEFAULT FALSE,
        `account_type` ENUM ('basic', 'premium', 'pro') DEFAULT 'basic',
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `last_login` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`username`),
        UNIQUE KEY `unique_email` (`email`),
        INDEX `idx_username` (`username`),
        INDEX `idx_email` (`email`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_markets_loggedin_phone` (
        `phone_imei` VARCHAR(255) NOT NULL,
        `username` VARCHAR(20) NOT NULL,
        `logged_in_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`phone_imei`),
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
        INDEX `idx_username` (`username`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_markets_loggedin_banking` (
        `player_id` VARCHAR(80) NOT NULL,
        `username` VARCHAR(20) NOT NULL,
        `logged_in_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`player_id`),
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
        INDEX `idx_username` (`username`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_markets_account_settings` (
        `username` VARCHAR(20) NOT NULL,
        `privacy_mode` BOOLEAN DEFAULT FALSE,
        PRIMARY KEY (`username`),
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_crypto` (
        `id` INT AUTO_INCREMENT PRIMARY KEY,
        `username` VARCHAR(20) NOT NULL,
        `symbol` VARCHAR(10) NOT NULL,
        `amount` DECIMAL(20, 8) NOT NULL DEFAULT 0.00000000,
        `averageBuyPrice` DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
        `totalInvested` DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
        `createdAt` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        `updatedAt` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY `unique_user_symbol` (`username`, `symbol`),
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
        INDEX `idx_username` (`username`),
        INDEX `idx_symbol` (`symbol`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_crypto_prices` (
        `id` INT AUTO_INCREMENT PRIMARY KEY,
        `symbol` VARCHAR(10) NOT NULL,
        `price` DECIMAL(15, 2) NOT NULL,
        `change` DECIMAL(15, 2) NOT NULL,
        `changePercent` DECIMAL(10, 4) NOT NULL,
        `high` DECIMAL(15, 2) NOT NULL,
        `low` DECIMAL(15, 2) NOT NULL,
        `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX `idx_symbol_timestamp` (`symbol`, `timestamp`),
        INDEX `idx_timestamp` (`timestamp`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_stocks` (
        `id` INT AUTO_INCREMENT PRIMARY KEY,
        `username` VARCHAR(20) NOT NULL,
        `symbol` VARCHAR(10) NOT NULL,
        `shares` INT NOT NULL DEFAULT 0,
        `averageBuyPrice` DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
        `totalInvested` DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
        `createdAt` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        `updatedAt` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY `unique_user_symbol` (`username`, `symbol`),
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
        INDEX `idx_username` (`username`),
        INDEX `idx_symbol` (`symbol`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_stocks_prices` (
        `id` INT AUTO_INCREMENT PRIMARY KEY,
        `symbol` VARCHAR(10) NOT NULL,
        `price` DECIMAL(15, 2) NOT NULL,
        `change` DECIMAL(15, 2) NOT NULL,
        `changePercent` DECIMAL(10, 4) NOT NULL,
        `high` DECIMAL(15, 2) NOT NULL,
        `low` DECIMAL(15, 2) NOT NULL,
        `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX `idx_symbol_timestamp` (`symbol`, `timestamp`),
        INDEX `idx_timestamp` (`timestamp`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE
    IF NOT EXISTS `tgg_asset_transactions` (
        `transactionId` INT AUTO_INCREMENT PRIMARY KEY,
        `username` VARCHAR(20) NOT NULL,
        `assetType` ENUM ('crypto', 'stock') NOT NULL,
        `symbol` VARCHAR(10) NOT NULL,
        `transactionType` ENUM (
            'buy',
            'sell',
            'transfer_send',
            'transfer_receive'
        ) NOT NULL,
        `amount` DECIMAL(20, 8) DEFAULT NULL COMMENT 'For crypto transactions',
        `shares` INT DEFAULT NULL COMMENT 'For stock transactions',
        `price` DECIMAL(15, 2) NOT NULL,
        `totalValue` DECIMAL(15, 2) NOT NULL,
        `transactionFee` DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
        `recipientUsername` VARCHAR(20) DEFAULT NULL COMMENT 'NULL for buy/sell, required for transfers',
        `metadata` JSON DEFAULT NULL COMMENT 'Additional transfer details (notes, etc.)',
        `createdAt` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        -- Foreign keys
        FOREIGN KEY (`username`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (`recipientUsername`) REFERENCES `tgg_markets_accounts` (`username`) ON DELETE SET NULL ON UPDATE CASCADE,
        -- Indexes for performance
        INDEX `idx_username` (`username`),
        INDEX `idx_recipient_username` (`recipientUsername`),
        INDEX `idx_symbol` (`symbol`),
        INDEX `idx_created_at` (`createdAt`),
        INDEX `idx_transaction_type` (`transactionType`),
        INDEX `idx_asset_type` (`assetType`),
        INDEX `idx_username_symbol` (`username`, `symbol`),
        INDEX `idx_username_created_at` (`username`, `createdAt`)
    ) CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;