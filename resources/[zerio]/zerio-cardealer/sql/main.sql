CREATE TABLE IF NOT EXISTS `zerio_cardealer-vehicles` (
    `id` int(10) AUTO_INCREMENT PRIMARY KEY,
    `model` varchar(64) NOT NULL,
    `label` varchar(64) NOT NULL,
    `orderprice` int(32) NOT NULL,
    `saleprice` int(32) NOT NULL,
    `description` longtext NOT NULL,
    `image` longtext NOT NULL,
    `category` varchar(64) NOT NULL,
    `cardealer` varchar(255) NOT NULL,
    `topspeed` int(3) NOT NULL,
    `acceleration` int(3) NOT NULL,
    `horsepower` int(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `zerio_cardealer-orders` (
    `id` int(10) AUTO_INCREMENT PRIMARY KEY,
    `model` varchar(64) NOT NULL,
    `modellabel` varchar(64) NOT NULL,
    `orderprice` int(32) NOT NULL,
    `saleprice` int(32) NOT NULL,
    `time` bigint(100) NOT NULL,
    `dateordered` bigint(100) NOT NULL,
    `color1` varchar(64) NOT NULL,
    `color2` varchar(64) NOT NULL,
    `orderedby` varchar(100) NOT NULL,
    `job` varchar(255) NOT NULL,
    `colorlabel` varchar(100) NOT NULL,
    `status` varchar(50) DEFAULT 'notsold',
    `saletime` int(50) NOT NULL DEFAULT 0,
    `boughtby` varchar(100) NOT NULL DEFAULT "",
    `image` longtext NOT NULL,
    `plate` varchar(8) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;