# Création Tables BDD : 

CREATE TABLE IF NOT EXISTS fb_MultiChestMarkers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    useType VARCHAR(50) NOT NULL,
    x FLOAT NOT NULL,
    y FLOAT NOT NULL,
    z FLOAT NOT NULL
);

CREATE TABLE `fb_MultiChest` (
  `id` int(11) NOT NULL,
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`content`))
) 