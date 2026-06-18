CREATE TABLE IF NOT EXISTS `fb_reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playerName` varchar(255) DEFAULT NULL,
  `playerId` int(11) DEFAULT NULL,
  `reason` text,
  `taken` tinyint(1) DEFAULT 0,
  `date` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
