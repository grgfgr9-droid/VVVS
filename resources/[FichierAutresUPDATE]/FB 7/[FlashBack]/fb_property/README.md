# SQL 

```sql
ALTER TABLE users ADD COLUMN current_property_id INT DEFAULT NULL;
```

```sql
CREATE TABLE `ex_Properties` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` varchar(255) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `posX` float NOT NULL,
  `posY` float NOT NULL,
  `posZ` float NOT NULL,
  `owned` tinyint(1) NOT NULL DEFAULT 0,
  `owner` varchar(255) DEFAULT NULL,
  `sellerName` varchar(255) DEFAULT NULL,
  `exitX` float DEFAULT NULL,
  `exitY` float DEFAULT NULL,
  `exitZ` float DEFAULT NULL,
  `date` datetime DEFAULT current_timestamp(),
  `state` varchar(1) NOT NULL DEFAULT '0',
  `lock` varchar(1) NOT NULL DEFAULT '0'
);
```

```sql
ALTER TABLE `ex_Properties`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;
COMMIT;
```


# CONFIG

Pour la config, il faut se rendre dans config.lua et dans server/logs.lua !