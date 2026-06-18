ALTER TABLE `users` ADD COLUMN `jail_time` INT(11) DEFAULT 0;

CREATE TABLE IF NOT EXISTS `fb_jail_inventory` (
  `identifier` varchar(60) NOT NULL,
  `inventory` longtext DEFAULT NULL,
  PRIMARY KEY (`identifier`)
);