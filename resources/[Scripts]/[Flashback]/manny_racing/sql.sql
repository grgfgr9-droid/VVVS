CREATE TABLE IF NOT EXISTS `manny_races` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `checkpoints` longtext NOT NULL,
  `created_by` varchar(50) DEFAULT NULL,
  `type` varchar(20) DEFAULT 'sprint',
  `laps` int(11) DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `manny_race_times` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `race_id` int(11) NOT NULL,
  `identifier` varchar(50) NOT NULL,
  `player_name` varchar(50) DEFAULT NULL,
  `time` int(11) NOT NULL,
  `vehicle` varchar(50) DEFAULT NULL,
  `date` timestamp DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `race_id` (`race_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
