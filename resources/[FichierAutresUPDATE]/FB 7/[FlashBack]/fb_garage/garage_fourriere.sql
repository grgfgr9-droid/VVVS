-- Encodage et fuseau horaire recommandés
SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ============================
--  Tables principales du script
-- ============================

-- Table des véhicules (utilisée par le garage et la fourrière)
CREATE TABLE IF NOT EXISTS `owned_vehicles` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `owner` VARCHAR(60),
  `plate` VARCHAR(12) NOT NULL,
  `model` VARCHAR(60),
  `displayname` VARCHAR(100),
  `label` VARCHAR(100),
  `type` VARCHAR(20),
  `job` VARCHAR(20),
  `job2` VARCHAR(20),
  `stored` TINYINT(1) DEFAULT 1,
  `stolen` TINYINT(1) DEFAULT 0,
  `mods` TEXT,
  `garage_name` VARCHAR(50),
  `etat` TEXT DEFAULT '{"engine_health":1000.0,"body_health":1000.0,"fuel_level":100.0}',
  `last_out_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `plate_unique` (`plate`),
  KEY `idx_owner` (`owner`),
  KEY `idx_job` (`job`),
  KEY `idx_job2` (`job2`),
  KEY `idx_type` (`type`),
  KEY `idx_stored` (`stored`),
  KEY `idx_garage_name` (`garage_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================
--  Correctif direct (bases existantes)
--  Ajoute la colonne `model` si elle manque
-- ============================
ALTER TABLE `owned_vehicles` ADD COLUMN IF NOT EXISTS `model` VARCHAR(60);
-- Si votre serveur ne supporte pas IF NOT EXISTS, utilisez plutôt:
-- ALTER TABLE `owned_vehicles` ADD COLUMN `model` VARCHAR(60);

-- ============================
--  Migration (bases existantes) - ajoute id et colonnes manquantes
-- ============================
DELIMITER //
CREATE PROCEDURE `migrate_garagenytos`()
BEGIN
  DECLARE v_exists INT DEFAULT 0;

  -- Ajout propre de id si absent (PK + AUTO_INCREMENT)
  SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'owned_vehicles' AND COLUMN_NAME = 'id';
  IF v_exists = 0 THEN
    SELECT COUNT(*) INTO v_exists FROM information_schema.TABLE_CONSTRAINTS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'owned_vehicles' AND CONSTRAINT_TYPE = 'PRIMARY KEY';
    IF v_exists > 0 THEN
      ALTER TABLE `owned_vehicles` DROP PRIMARY KEY;
    END IF;

    ALTER TABLE `owned_vehicles` ADD COLUMN `id` INT NULL;
    SET @row := 0;
    UPDATE `owned_vehicles` SET `id` = (@row := @row + 1) ORDER BY `plate`;
    ALTER TABLE `owned_vehicles` ADD PRIMARY KEY (`id`);
    ALTER TABLE `owned_vehicles` MODIFY `id` INT NOT NULL AUTO_INCREMENT;
  END IF;

  -- Ajoute les colonnes manquantes utilisées par le script
  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='owner';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `owner` VARCHAR(60); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='plate';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `plate` VARCHAR(12) NOT NULL; END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='model';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `model` VARCHAR(60); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='displayname';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `displayname` VARCHAR(100); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='label';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `label` VARCHAR(100); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='type';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `type` VARCHAR(20); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='job';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `job` VARCHAR(20); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='job2';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `job2` VARCHAR(20); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='stored';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `stored` TINYINT(1) DEFAULT 1; END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='stolen';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `stolen` TINYINT(1) DEFAULT 0; END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='mods';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `mods` TEXT; END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='garage_name';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `garage_name` VARCHAR(50); END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='etat';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `etat` TEXT DEFAULT '{"engine_health":1000.0,"body_health":1000.0,"fuel_level":100.0}'; END IF;

  SET v_exists = 0; SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND COLUMN_NAME='last_out_time';
  IF v_exists = 0 THEN ALTER TABLE `owned_vehicles` ADD COLUMN `last_out_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP; END IF;

  -- Index unique sur plate si absent
  SELECT COUNT(*) INTO v_exists FROM information_schema.STATISTICS
   WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='owned_vehicles' AND INDEX_NAME='plate_unique';
  IF v_exists = 0 THEN
    ALTER TABLE `owned_vehicles` ADD UNIQUE KEY `plate_unique` (`plate`);
  END IF;

  -- Garages.type si absent
  SELECT COUNT(*) INTO v_exists FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='garages' AND COLUMN_NAME='type';
  IF v_exists = 0 THEN ALTER TABLE `garages` ADD COLUMN `type` VARCHAR(20) DEFAULT 'car'; END IF;

END //
DELIMITER ;

CALL `migrate_garagenytos`();
DROP PROCEDURE `migrate_garagenytos`;

-- Table des garages (positions au format JSON)
CREATE TABLE IF NOT EXISTS `garages` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  `position` JSON NOT NULL,
  `heading` FLOAT NOT NULL,
  `spawn_points` JSON NOT NULL,
  `store_point` JSON NOT NULL,
  `type` VARCHAR(20) DEFAULT 'car',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table des positions de fourrière (positions en LONGTEXT)
CREATE TABLE IF NOT EXISTS `fourrieres_pos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `position` LONGTEXT NOT NULL,
  `spawn_point` LONGTEXT NOT NULL,
  `price` INT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `fourriere_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table des véhicules en fourrière
CREATE TABLE IF NOT EXISTS `fourriere_vehicles` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `vehicle_id` INT NOT NULL,
  `plate` VARCHAR(12) NOT NULL,
  `fourriere_id` INT NOT NULL,
  `date_added` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_id` (`vehicle_id`),
  KEY `idx_plate` (`plate`),
  KEY `idx_fourriere_id` (`fourriere_id`),
  CONSTRAINT `fk_fourriere_vehicles_fourrieres_pos`
    FOREIGN KEY (`fourriere_id`) REFERENCES `fourrieres_pos`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


