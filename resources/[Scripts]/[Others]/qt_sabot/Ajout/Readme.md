## Ajout dans la BDD ##

CREATE TABLE IF NOT EXISTS `qt_sabots` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `plate` varchar(8) NOT NULL,
    `model` varchar(255) NOT NULL,
    `posX` float NOT NULL,
    `posY` float NOT NULL,
    `posZ` float NOT NULL,
    `heading` float NOT NULL,
    `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

## Ajout des item dans ox_inventory ##

['sabot_vehicule'] = {
    label = 'Sabot de véhicule',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Un sabot pour immobiliser les véhicules',
    client = {
        image = 'sabot_vehicule.png',
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },
        usetime = 2500,
    }
},

['cle_sabot'] = {
    label = 'Clé de sabot',
    weight = 200,
    stack = true,
    close = true,
    description = 'Permet de retirer un sabot de véhicule',
    client = {
        image = 'cle_sabot.png',
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },
        usetime = 2500,
    }
},