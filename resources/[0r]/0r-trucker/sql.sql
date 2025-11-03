CREATE TABLE IF NOT EXISTS `0r_trucker` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` longtext NOT NULL,
  `level` int(11) NOT NULL DEFAULT 0,
  `rep` int(11) NOT NULL DEFAULT 0,
  `name` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;