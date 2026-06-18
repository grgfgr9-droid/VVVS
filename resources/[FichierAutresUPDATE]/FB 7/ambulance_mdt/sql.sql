CREATE TABLE IF NOT EXISTS `ambulance_mdt_reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `author` varchar(50) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `description` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `ambulance_mdt_users` (
  `identifier` varchar(60) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `rank` varchar(50) DEFAULT 'ambulancier',
  PRIMARY KEY (`identifier`)
);

CREATE TABLE IF NOT EXISTS `ambulance_mdt_citizen_data` (
  `identifier` varchar(60) NOT NULL,
  `mugshot_url` LONGTEXT DEFAULT NULL,
  `blood_type` varchar(10) DEFAULT NULL,
  `allergies` text,
  `medical_notes` text,
  PRIMARY KEY (`identifier`)
);

CREATE TABLE IF NOT EXISTS `ambulance_mdt_officer_info` (
  `identifier` varchar(60) NOT NULL,
  `matricule` varchar(50) DEFAULT NULL,
  `note` text,
  PRIMARY KEY (`identifier`)
);
