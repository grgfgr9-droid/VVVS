CREATE TABLE IF NOT EXISTS `mdt_reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `author` varchar(50) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `description` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `mdt_warrants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `target_name` varchar(100) DEFAULT NULL,
  `reason` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `mdt_users` (
  `identifier` varchar(60) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `rank` varchar(50) DEFAULT 'officer',
  PRIMARY KEY (`identifier`)
);

CREATE TABLE IF NOT EXISTS `mdt_convictions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `char_identifier` varchar(60) DEFAULT NULL,
  `offense` varchar(255) DEFAULT NULL,
  `sentence` varchar(255) DEFAULT NULL,
  `author` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `mdt_citizen_data` (
  `identifier` varchar(60) NOT NULL,
  `mugshot_url` varchar(255) DEFAULT NULL,
  `notes` text,
  `job` varchar(100) DEFAULT NULL,
  `licenses` text DEFAULT NULL,
  PRIMARY KEY (`identifier`)
);

-- Note: mdt_users rank column can store 'etatmajor'
-- ALTER TABLE `mdt_users` ADD COLUMN `rank` varchar(50) DEFAULT 'officer';

CREATE TABLE IF NOT EXISTS `mdt_officer_info` (
  `identifier` varchar(60) NOT NULL,
  `matricule` varchar(50) DEFAULT NULL,
  `note` text,
  PRIMARY KEY (`identifier`)
);

CREATE TABLE IF NOT EXISTS `mdt_vehicle_data` (
  `plate` varchar(12) NOT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`plate`)
);

CREATE TABLE IF NOT EXISTS `mdt_evidence` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `report_id` int(11) NOT NULL,
  `url` text NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `type` varchar(50) DEFAULT 'photo',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);
