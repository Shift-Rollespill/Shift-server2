-- Tabellene lages automatisk ved oppstart (install.sql trengs ikke).
DB = { ready = false }

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_stock` (
            `dealer` VARCHAR(50) NOT NULL,
            `model` VARCHAR(60) NOT NULL,
            `stock` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`dealer`, `model`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_used` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(50) NOT NULL,
            `model` VARCHAR(60) NOT NULL,
            `plate` VARCHAR(12) NULL,
            `props` LONGTEXT NULL,
            `engine` INT NOT NULL DEFAULT 100,
            `body` INT NOT NULL DEFAULT 100,
            `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `dealer` (`dealer`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_sales` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(50) NOT NULL,
            `kind` VARCHAR(20) NOT NULL,
            `model` VARCHAR(60) NOT NULL,
            `price` INT NOT NULL DEFAULT 0,
            `commission` INT NOT NULL DEFAULT 0,
            `buyer_citizenid` VARCHAR(50) NULL,
            `buyer_name` VARCHAR(100) NULL,
            `seller_citizenid` VARCHAR(50) NULL,
            `seller_name` VARCHAR(100) NULL,
            `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `dealer_time` (`dealer`, `created_at`)
        )
    ]])
    -- Eldre versjon av tabellen manglet selgernavn.
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_sales` ADD COLUMN IF NOT EXISTS `seller_name` VARCHAR(100) NULL')
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_orders` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(50) NOT NULL,
            `citizenid` VARCHAR(50) NOT NULL,
            `name` VARCHAR(100) NOT NULL,
            `models` LONGTEXT NOT NULL,
            `cost` INT NOT NULL DEFAULT 0,
            `status` VARCHAR(20) NOT NULL DEFAULT 'active',
            `stored` INT NOT NULL DEFAULT 0,
            `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `finished_at` TIMESTAMP NULL,
            PRIMARY KEY (`id`),
            KEY `dealer` (`dealer`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_showroom` (
            `dealer` VARCHAR(50) NOT NULL,
            `slot` INT NOT NULL,
            `model` VARCHAR(60) NOT NULL,
            `color` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`dealer`, `slot`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_kiosks` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(50) NOT NULL,
            `model` VARCHAR(80) NOT NULL,
            `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL,
            `nx` FLOAT NOT NULL DEFAULT 0, `ny` FLOAT NOT NULL DEFAULT 1, `nz` FLOAT NOT NULL DEFAULT 0,
            `created_by` VARCHAR(50) NULL,
            PRIMARY KEY (`id`)
        )
    ]])
    -- Katalogskjermer av typen «erstatt»: egen prop på plassen til en skjult prop.
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `kind` VARCHAR(10) NOT NULL DEFAULT \'tekstur\'')
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `heading` FLOAT NOT NULL DEFAULT 0')
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `base_x` FLOAT NULL')
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `base_y` FLOAT NULL')
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `base_z` FLOAT NULL')
    MySQL.query.await('ALTER TABLE `shift_bilforhandler_kiosks` ADD COLUMN IF NOT EXISTS `hide_id` INT NULL')
    -- Ekstra utstillingsplasser (/forshowroom plasser). slot = 100 + id.
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_bilforhandler_spots` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(50) NOT NULL,
            `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL, `h` FLOAT NOT NULL,
            `rotate` FLOAT NULL,
            `created_by` VARCHAR(50) NULL,
            PRIMARY KEY (`id`)
        )
    ]])
    -- Import-oppdrag som var i gang da serveren stoppet, kan ikke fortsette.
    MySQL.update.await("UPDATE `shift_bilforhandler_orders` SET `status` = 'failed', `finished_at` = NOW() WHERE `status` = 'active'")
    DB.ready = true
    TriggerEvent('shift_bilforhandler:dbReady')
end)

function DB.await()
    while not DB.ready do Wait(50) end
end
