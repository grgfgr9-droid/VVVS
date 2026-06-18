ALTER TABLE bank_datas ADD COLUMN date_tmp DATE;

UPDATE bank_datas
SET date_tmp = STR_TO_DATE(date, '%Y-%m-%d')
WHERE date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';

UPDATE bank_datas
SET date_tmp = STR_TO_DATE(date, '%d/%m/%Y')
WHERE date_tmp IS NULL
  AND date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';

UPDATE bank_datas
SET date_tmp = CURDATE()
WHERE date_tmp IS NULL;
ALTER TABLE bank_datas DROP COLUMN date;
ALTER TABLE bank_datas CHANGE COLUMN date_tmp date DATE NOT NULL;

CREATE INDEX idx_bank_datas_acc_date ON bank_datas (accountId, date);
