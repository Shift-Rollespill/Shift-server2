-- Gjenoppretter PRIMARY KEY + AUTO_INCREMENT på id-kolonner som forsvant i
-- DB-dumpen (sql.sql) ved flyttingen. Uten dette feiler INSERT uten id med
-- "Field 'id' doesn't have a default value" (sql_mode er STRICT_TRANS_TABLES).
-- Eksisterende rader beholder id-en sin; rader med id=0 får nytt nummer.
-- Kjøres én gang per database (feiler med "Multiple primary key" hvis allerede kjørt).

ALTER TABLE `0r_trucker`                   MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `0resmon_builder_job_profiles` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `business_orders`              MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `casino_cache`                 MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`ID`);
ALTER TABLE `casino_players`               MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`ID`);
ALTER TABLE `dealers`                      MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `dealership_imports`           MODIFY `id` int(10) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `dealership_sells`             MODIFY `id` int(10) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `dealership_showroom`          MODIFY `id` int(10) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `dealership_stock`             MODIFY `id` int(10) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `gg_studio_busjob`             MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `gg_studio_global`             MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `lapraces`                     MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `occasion_vehicles`            MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `player_jobs_activity`         MODIFY `id` int(10) unsigned NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `player_mails`                 MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `player_priv_garages`          MODIFY `id` int(11) unsigned NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `player_vehicles`              MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
ALTER TABLE `police_lockers`               MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, ADD PRIMARY KEY (`id`);
