
DROP TABLE IF EXISTS `bank_transactions`;
DROP TABLE IF EXISTS `bank_datas`;
DROP TABLE IF EXISTS `bank_accounts`;

-- Comptes bancaires
CREATE TABLE `bank_accounts` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `owner` VARCHAR(150) DEFAULT NULL,
  `name` VARCHAR(50) NOT NULL,
  `iban` VARCHAR(50) NOT NULL,
  `pin` VARCHAR(4) NOT NULL,
  `balance` INT NOT NULL DEFAULT 0,
  `frozen` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_bank_accounts_iban` (`iban`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Données journalières (revenus/depenses) par compte
CREATE TABLE `bank_datas` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `revenus` INT NOT NULL DEFAULT 0,
  `depenses` INT NOT NULL DEFAULT 0,
  `date` DATE NOT NULL,
  `accountId` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_bank_datas_account_date` (`accountId`,`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE `bank_transactions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `accountId` VARCHAR(50) NOT NULL,
  `reason` VARCHAR(200) DEFAULT NULL,
  `more` VARCHAR(200) DEFAULT NULL,
  `montant` INT NOT NULL,
  `type` VARCHAR(20) NOT NULL,
  `date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_bank_transactions_accountId` (`accountId`),
  KEY `idx_bank_transactions_date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


