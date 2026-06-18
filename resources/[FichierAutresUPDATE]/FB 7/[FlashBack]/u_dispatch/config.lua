-- ========================================
-- CONFIGURATION DU SCRIPT DISPATCH
-- ========================================

Config = {}

-- ========================================
-- CONFIGURATION GÉNÉRALE
-- ========================================

Config.Framework = 'esx' -- 'auto', 'esx', 'qb-core', 'standalone'
Config.Locale = 'fr' -- 'fr', 'en'
Config.Debug = false -- Active les logs de debug

-- ========================================
-- CONFIGURATION DE LA BASE DE DONNÉES
-- ========================================

Config.Database = {
    enabled = true,
    vehicles_table = 'dispatch_vehicles',
    citizens_table = 'dispatch_citizens',
    bracelets_table = 'dispatch_bracelets',
    profiles_table = 'dispatch_profiles',
    patients_table = 'dispatch_patients',
    rapports_table = 'dispatch_rapports',
    backup_interval = 3600000 -- Sauvegarde automatique toutes les heures
}

-- ========================================
-- CONFIGURATION DES PERFORMANCES
-- ========================================

Config.Performance = {
    max_notifications = 50,
    max_vehicles = 100,
    max_citizens = 100,
    max_bracelets = 50,
    cleanup_interval = 300000, -- 5 minutes
    refresh_rate = 1000, -- 1 seconde
    max_units = 50
}

-- ========================================
-- CONFIGURATION DES NOTIFICATIONS
-- ========================================

Config.Notifications = {
    -- Configuration générale
    sound_enabled = true,
    sound_file = 'notif.mp3',
    sound_volume = 0.3,
    show_timestamp = true,
    auto_hide_delay = 6500, -- 5 secondes
    
    -- Option pour désactiver complètement le son
    disable_sound_completely = false, -- Mettre à true pour désactiver tous les sons
    
    -- Configuration des alertes en haut à droite
    alert_notifications = {
        enabled = true,
        position = 'top-right', -- 'top-right', 'top-left', 'bottom-right', 'bottom-left'
        max_displayed = 5,
        animation_duration = 1000, -- millisecondes
        slide_direction = 'right' -- 'left', 'right'
    },
    
    -- Configuration des notifications du menu
    menu_notifications = {
        enabled = true,
        persistent = true, -- Ne disparaissent pas automatiquement
        max_history = 250
    }
}

-- ========================================
-- CONFIGURATION DES BLIPS
-- ========================================

Config.Blips = {    
    -- Blips de position des unités
    position = {
        enabled = true,
        refresh_rate = 10000, -- 10 secondes
        duration = 30000, -- 30 secondes
        show_all_jobs = true,
        sprite = 1,
        color = 3,
        scale = 0.8
    },
    
    -- Blips des véhicules de service
    service_vehicles = {
        enabled = true,
        refresh_rate = 10000, -- 10 secondes
        show_only_job = true, -- Visible seulement pour les joueurs du job
        scale = 0.8,
        
        -- Configuration par type de véhicule
        vehicle_types = {
            -- Véhicules de police SASP
            ['bcpd10'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule SASP"
            },
            ['sheriff'] = {
                sprite = 56,
                color = 3,
                name = "Buffalo SASP"
            },
            ['SHERIFF2'] = {
                sprite = 56,
                color = 3,
                name = "Scoot SASP"
            },
            ['POLICE'] = {
                sprite = 56,
                color = 3,
                name = "Fugitive SASP"
            },
            ['bretro'] = {
                sprite = 226,
                color = 3,
                name = "Moto SASP"
            },
            ['SHERIFF2'] = {
                sprite = 56,
                color = 3,
                name = "Alamo SASP"
            },

            
            -- Véhicules d'ambulance/EMS
            ['ambulance'] = {
                sprite = 61,
                color = 1,
                name = "Ambulance"
            },
            ['firetruk'] = {
                sprite = 61,
                color = 1,
                name = "Camion de pompiers"
            },
            ['firetruk2'] = {
                sprite = 61,
                color = 1,
                name = "Camion de pompiers"
            },
            ['lguard'] = {
                sprite = 61,
                color = 1,
                name = "Véhicule EMS"
            },
            
            -- Hélicoptères
            ['polmav'] = {
                sprite = 43,
                color = 3,
                name = "Hélicoptère Police"
            },
            ['buzzard2'] = {
                sprite = 43,
                color = 3,
                name = "Hélicoptère Police"
            },
            ['frogger'] = {
                sprite = 43,
                color = 1,
                name = "Hélicoptère EMS"
            },
            ['maverick'] = {
                sprite = 43,
                color = 1,
                name = "Hélicoptère EMS"
            },
            ['supervolito'] = {
                sprite = 43,
                color = 1,
                name = "Hélicoptère EMS"
            },
            
            -- Bateaux
            ['dinghy'] = {
                sprite = 471,
                color = 3,
                name = "Bateau Police"
            },
            ['jetmax'] = {
                sprite = 471,
                color = 3,
                name = "Bateau Police"
            },
            ['marquis'] = {
                sprite = 471,
                color = 1,
                name = "Bateau EMS"
            },
            ['seashark'] = {
                sprite = 471,
                color = 1,
                name = "Bateau EMS"
            },
            ['predator'] = {
                sprite = 471,
                color = 3,
                name = "Bateau Police"
            },
            
            -- Motos
            ['pcj'] = {
                sprite = 226,
                color = 3,
                name = "Moto Police"
            },
            ['sanchez'] = {
                sprite = 226,
                color = 3,
                name = "Moto Police"
            },
            ['faggio'] = {
                sprite = 226,
                color = 3,
                name = "Moto Police"
            },
            ['hakuchou'] = {
                sprite = 226,
                color = 3,
                name = "Moto Police"
            },
            ['bati'] = {
                sprite = 226,
                color = 3,
                name = "Moto Police"
            },
            
            -- Véhicules spéciaux
            ['riot'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule Anti-émeute"
            },
            ['riot2'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule Anti-émeute"
            },
            ['fbi'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule FBI"
            },
            ['fbi2'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule FBI"
            },
            ['fbi3'] = {
                sprite = 56,
                color = 3,
                name = "Véhicule FBI"
            }
        },
        
        -- Jobs autorisés à voir les blips
        allowed_jobs = {
            'police',
            'police_sasp_nord',
            'sheriff', 
            'ambulance',
            'fire',
            'bcso',
            'lspd',
            'sasp'
        }
    },
    
    -- Blips des coups de feu
    gunshot = {
        enabled = true,
        sprite = 110,
        color = 3,
        scale = 1.0,
        duration = 30000,
        radius = 50.0,
        jobs = {'police', 'sheriff'}
    },
    
    -- Blips des notifications d'alerte
    notifications = {
        enabled = true,
        default_duration = 60000, -- 60 secondes par défaut
        
        -- Types d'alertes avec configuration spécifique
        types = {
            ['vol de voiture'] = {
                sprite = 225,
                color = 1,
                scale = 1.2,
                duration = 90000,
                name = "Vol de véhicule"
            },
            ['car theft'] = {
                sprite = 225,
                color = 1,
                scale = 1.2,
                duration = 90000,
                name = "Vol de véhicule"
            },
            ['coup de feu'] = {
                sprite = 110,
                color = 3,
                scale = 1.0,
                duration = 120000,
                name = "Coup de feu"
            },
            ['gunshot'] = {
                sprite = 110,
                color = 3,
                scale = 1.0,
                duration = 120000,
                name = "Coup de feu"
            },
            ['VentedeDrogue'] = {
                sprite = 40,
                color = 5,
                scale = 1.1,
                duration = 90000,
                name = "VentedeDrogue"
            },
            ['burglary'] = {
                sprite = 40,
                color = 5,
                scale = 1.1,
                duration = 90000,
                name = "Cambriolage"
            },
            ['accident'] = {
                sprite = 380,
                color = 5,
                scale = 1.2,
                duration = 90000,
                name = "Accident"
            },
            ['crash'] = {
                sprite = 380,
                color = 5,
                scale = 1.2,
                duration = 90000,
                name = "Accident"
            },
         ['renfort'] = {
   sprite = 0,      -- drapeau
    color = 0,         -- vert
    scale = 0.0,
    duration = 60000,
    name = ""
},

['renfort2'] = {
    sprite = 38,      -- drapeau
    color = 47,         -- vert
    scale = 0.8,
    duration = 60000,
    name = "Demande de renfort niveau 2"
},

['renfort3'] = {
    sprite = 38,      -- drapeau
    color = 1,         -- vert
    scale = 0.8,
    duration = 60000,
    name = "Demande de renfort niveau 3"
}

        },
        
        -- Configuration par défaut pour les types non définis
        default = {
            sprite = 1,
            color = 1,
            scale = 1.0,
            duration = 60000,
            name = "Alerte"
        }
    }
}

Config.Detection = {
    -- Détection des coups de feu
    gunshot = {
        enabled = true,
        delay_between_alerts = 5000,
        detection_range = 100.0,
        witness_required = false,
        witness_range = 50.0,
        police_jobs = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp', 'doctor'},
        exclude_police_jobs = false,
        excluded_weapons = {
            'WEAPON_STUNGUN',
            'WEAPON_FLARE',
            'WEAPON_FIREWORK'
        },
        silenced_weapons_ignored = true
    },

    -- Détection des vols de véhicules
    vehicle_theft = {
        enabled = true,
        detection_range = 30.0,
        npc_flee_chance = 85,
        npc_fight_chance = 25,
        npc_weapon_hash = 'WEAPON_PISTOL',
        flee_duration = 15000,
        alert_jobs = {'police'}
    },

    -- Détection vente de drogue
    drug_deal = {
        enabled = true,
        chance = 30, -- probabilité %
        range = 50.0,
        police_jobs = {'police', 'police_sasp_nord', 'sheriff', 'lspd', 'bcso', 'sasp'},
        cooldown = 60000
    }
}




-- ========================================
-- CONFIGURATION DES JOBS
-- ========================================

Config.Jobs = {
    ['police'] = {
        label = 'SASP Sud',
        color = '#3498db',
        categories = {
            ['recherche'] = {
                label = 'Recherches',
                icon = 'fas fa-search',
                color = '#9b59b6'
            },
            ['bracelets'] = {
                label = 'Bracelets',
                icon = 'fas fa-link',
                color = '#e67e22'
            },
            ['patrol'] = {
                label = 'Patrouille',
                icon = 'fas fa-car',
                color = '#3498db'
            },
            ['swat'] = {
                label = 'SWAT',
                icon = 'fas fa-shield-alt',
                color = '#e74c3c'
            }
        }
    },
    ['police_sasp_nord'] = {
        label = 'SASP Nord',
        color = '#2980b9',
        categories = {
            ['recherche'] = {
                label = 'Recherches',
                icon = 'fas fa-search',
                color = '#9b59b6'
            },
            ['bracelets'] = {
                label = 'Bracelets',
                icon = 'fas fa-link',
                color = '#e67e22'
            },
            ['patrol'] = {
                label = 'Patrouille',
                icon = 'fas fa-car',
                color = '#2980b9'
            },
            ['swat'] = {
                label = 'SWAT',
                icon = 'fas fa-shield-alt',
                color = '#e74c3c'
            }
        }
    },
    ['ambulance'] = {
        label = 'EMS',
        color = '#e74c3c',
        categories = {
            ['patients'] = {
                label = 'Patients',
                icon = 'fas fa-user-injured',
                color = '#e67e22',
                fields = {
                    { name = 'firstName', label = 'Prénom', type = 'text', required = true },
                    { name = 'lastName', label = 'Nom', type = 'text', required = true },
                    { name = 'injury', label = 'Blessure', type = 'text', required = true },
                    { name = 'diagnosis', label = 'Diagnostic', type = 'text', required = false },
                    { name = 'treatment', label = 'Traitement', type = 'text', required = false },
                    { name = 'urgency', label = 'Niveau e:la\'urgence', type = 'select', options = {'Faible', 'Moyen', 'Élevé'}, required = true },
                    { name = 'color', label = 'Couleur', type = 'color', required = false }
                }
            },
            ['rapports'] = {
                label = 'Rapports médicaux',
                icon = 'fas fa-file-medical',
                color = '#e74c3c',
                fields = {
                    { name = 'patient', label = 'Patient', type = 'text', required = true },
                    { name = 'date', label = 'Date', type = 'date', required = true },
                    { name = 'description', label = 'Description', type = 'textarea', required = true },
                    { name = 'medic', label = 'Médecin', type = 'text', required = true },
                    { name = 'color', label = 'Couleur', type = 'color', required = false }
                }
            },
            ['helicopter'] = {
                label = 'Hélicoptère',
                icon = 'fas fa-helicopter',
                color = '#27ae60'
            },
            ['rescue'] = {
                label = 'Secours',
                icon = 'fas fa-life-ring',
                color = '#f39c12'
            }
        },
        permissions = {
            canAddPatient = true,
            canEditPatient = true,
            canDeletePatient = true,
            canAddReport = true,
            canEditReport = true,
            canDeleteReport = true
        }
    },
    ['mechanic'] = {
        label = 'MECA',
        color = '#f39c12',
        categories = {
            ['repair'] = {
                label = 'Réparation',
                icon = 'fas fa-wrench',
                color = '#f39c12'
            },
            ['tow'] = {
                label = 'Dépannage',
                icon = 'fas fa-truck',
                color = '#34495e'
            }
        }
    },
    ['lifeinvader'] = {
        label = 'Lifeinvader',
        color = '#8e44ad',
        categories = {
            ['reportage'] = {
                label = 'Reportages',
                icon = 'fas fa-newspaper',
                color = '#8e44ad'
            },
            ['citoyens'] = {
                label = 'Citoyens',
                icon = 'fas fa-users',
                color = '#16a085'
            }
        }
    }
}

-- ========================================
-- CONFIGURATION DES PERMISSIONS
-- ========================================

Config.Permissions = {
    ['police'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['police_sasp_nord'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['sheriff'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['bcso'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['lspd'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['sasp'] = {'police', 'police_sasp_nord', 'sheriff', 'bcso', 'lspd', 'sasp'},
    ['ambulance'] = {'ambulance', 'doctor'},
    ['mechanic'] = {'mechanic'},
    ['lifeinvader'] = {'lifeinvader'}
}

-- ========================================
-- CONFIGURATION DES CODES D'UNITÉ
-- ========================================

Config.UnitCodes = {
    ['N/A'] = {
        color = '#6c757d',
        width = '50px'
    },
    ['CODE 6'] = {
        color = '#09ff00',
        width = '70px'
    },
    ['CODE 7'] = {
        color = '#09ff00',
        width = '70px'
    },
    ['10-56'] = {
        color = '#ff0000',
        width = '60px'
    },
    ['10-6'] = {
        color = '#ff0000',
        width = '60px'
    },
    ['10-38'] = {
        color = '#ff0000',
        width = '60px'
    },
    ['10-23'] = {
        color = '#ff0000',
        width = '60px'
    },
    ['10-97'] = {
        color = '#ff0000',
        width = '60px'
    }
}

-- ========================================
-- CONFIGURATION DES RENFORTS
-- ========================================

Config.Backup = {
    ['police'] = {
   level1 = {
    label = 'Backup SASP SUD niveau 1',
    color = '#28a745',
    blip = {
        sprite = 38, -- drapeau
        color = 2,    -- vert
        scale = 0.8,
        duration = 60000
    }
},

  level2 = {
    label = 'Backup SASP SUD niveau 2',
    color = '#fd7e14',
    blip = {
        sprite = 38, -- drapeau
        color = 47,   -- orange
        scale = 0.8,
        duration = 90000
    }
},

   level3 = {
    label = 'Backup SASP SUD niveau 3',
    color = '#dc3545',
    blip = {
        sprite = 38, -- drapeau
        color = 1,    -- rouge
        scale = 0.8,
        duration = 120000
    }
}

    },
    ['police_sasp_nord'] = {
        level1 = {
            label = 'Backup Nord Niveau 1',
            color = '#28a745',
            blip = {
                sprite = 1,
                color = 2,
                scale = 1.0,
                duration = 60000
            }
        },
        level2 = {
            label = 'Backup Nord Niveau 2',
            color = '#fd7e14',
            blip = {
                sprite = 1,
                color = 17,
                scale = 1.2,
                duration = 90000
            }
        },
        level3 = {
            label = 'Backup Nord Niveau 3',
            color = '#dc3545',
            blip = {
                sprite = 1,
                color = 1,
                scale = 1.5,
                duration = 120000
            }
        }
    },
    ['police_global'] = {
        level1 = {
            label = 'Backup Global Police',
            color = '#007bff',
            blip = {
                sprite = 1,
                color = 3,
                scale = 1.2,
                duration = 70000
            }
        }
    },
    ['ambulance'] = {
        level1 = {
            label = 'Assistance Médicale',
            color = '#28a745',
            blip = {
                sprite = 61,
                color = 2,
                scale = 1.0,
                duration = 60000
            }
        },
        level2 = {
            label = 'Urgence Médicale',
            color = '#fd7e14',
            blip = {
                sprite = 61,
                color = 17,
                scale = 1.2,
                duration = 90000
            }
        },
        level3 = {
            label = 'Code Rouge',
            color = '#dc3545',
            blip = {
                sprite = 61,
                color = 1,
                scale = 1.5,
                duration = 120000
            }
        }
    },
    ['mechanic'] = {
        level1 = {
            label = 'Dépannage Simple',
            color = '#28a745',
            blip = {
                sprite = 544,
                color = 5,
                scale = 1.0,
                duration = 60000
            }
        },
        level2 = {
            label = 'Dépannage Urgent',
            color = '#fd7e14',
            blip = {
                sprite = 544,
                color = 17,
                scale = 1.2,
                duration = 90000
            }
        },
        level3 = {
            label = 'Intervention Prioritaire',
            color = '#dc3545',
            blip = {
                sprite = 544,
                color = 1,
                scale = 1.5,
                duration = 120000
            }
        }
    },
    ['lifeinvader'] = {
        level1 = {
            label = 'Reportage Urgent',
            color = '#8e44ad',
            blip = {
                sprite = 135,
                color = 7,
                scale = 1.0,
                duration = 60000
            }
        }
    }
}

-- ========================================
-- CONFIGURATION DES TRADUCTIONS
-- ========================================

Config.Locales = {
    ['fr'] = {
        open_dispatch = 'Ouvrir/Fermer le Dispatch',
       -- no_access = 'Vous n\'avez pas accès au dispatch',
        new_unit = 'Nouvelle Unité',
        waiting = 'En attente...',
        backup_sent = 'Demande de renfort envoyée',
        all_units_assigned = 'Toutes les unités ont été assignées à l\'appel',
        waypoint_set = 'Waypoint défini vers l\'appel',
        waypoint_set_to = 'Waypoint défini vers',
        position_unavailable = 'Position non disponible',
        message_system_not_implemented = 'Système de messages non implémenté',
        priority_updated = 'Priorité mise à jour',
        notifications = 'Notifications',
        enabled = 'activées',
        disabled = 'désactivées',
        test_notifications_sent = 'Notifications de test envoyées',
        requested = 'demandé',
        requested_by = 'Demandé par',
        armed_car_theft = 'Vol de voiture',
        attempted_car_theft = 'Tentative de vol de voiture à main armée',
        gunshot = 'Coup de feu',
        burglary_in_progress = 'Cambriolage en cours',
        traffic_accident = 'Accident de la route',
        vehicles = 'Véhicules',
        citizens = 'Citoyens',
        bracelets = 'Bracelets Électroniques',
        notifications_tab = 'Notifications',
        units_tab = 'Unités',
        searches_tab = 'Recherche',
        bracelets_tab = 'Bracelets',
        plate = 'Plaque',
        model = 'Modèle',
        reason = 'Motif',
        location = 'Lieu',
        first_name = 'Prénom',
        last_name = 'Nom',
        description = 'Description',
        name = 'Nom',
        color = 'Couleur',
        save = 'Sauvegarder',
        cancel = 'Annuler',
        edit = 'Modifier',
        delete = 'Supprimer',
        add = 'Ajouter',
        just_now = 'à l\'instant'
    },
    ['en'] = {
        open_dispatch = 'Open/Close Dispatch',
        no_access = 'You don\'t have access to dispatch',
        new_unit = 'New Unit',
        waiting = 'Waiting...',
        backup_sent = 'Backup request sent',
        all_units_assigned = 'All units have been assigned to the call',
        waypoint_set = 'Waypoint set to call',
        waypoint_set_to = 'Waypoint set to',
        position_unavailable = 'Position unavailable',
        message_system_not_implemented = 'Message system not implemented',
        priority_updated = 'Priority updated',
        notifications = 'Notifications',
        enabled = 'enabled',
        disabled = 'disabled',
        test_notifications_sent = 'Test notifications sent',
        requested = 'requested',
        requested_by = 'Requested by',
        armed_car_theft = 'Armed car theft',
        attempted_car_theft = 'Attempted car theft',
        gunshot = 'Gunshot',
        burglary_in_progress = 'Burglary in progress',
        traffic_accident = 'Traffic accident',
        vehicles = 'Vehicles',
        citizens = 'Citizens',
        bracelets = 'Electronic Bracelets',
        notifications_tab = 'Notifications',
        units_tab = 'Units',
        searches_tab = 'Search',
        bracelets_tab = 'Bracelets',
        plate = 'Plate',
        model = 'Model',
        reason = 'Reason',
        location = 'Location',
        first_name = 'First Name',
        last_name = 'Last Name',
        description = 'Description',
        name = 'Name',
        color = 'Color',
        save = 'Save',
        cancel = 'Cancel',
        edit = 'Edit',
        delete = 'Delete',
        add = 'Add',
        just_now = 'just now'
    }
}

Config.Logs = {
    enabled = true,
    debug = false,
    
    webhook_url = "https://discord.com/api/webhooks/1401480256778670110/QMy_syz3bgAfojHk_WeFJxjCjZmvLFoVb4c_VXzUV_7qx_61SVlP0bTBV5c8DE80bIXI",
    bot_name = "u_dispatch Logger",
    bot_avatar = "https://i.imgur.com/example.png",
    
    colors = {
        success = 0x2ecc71,
        error = 0xe74c3c,
        warning = 0xf39c12,
        info = 0x3498db,
        purple = 0x9b59b6
    },
    
    actions = {
        unit_created = {
            enabled = true,
            color = "success",
            title = "🆕 Nouvelle Unité Créée",
            webhook_url = nil
        },
        unit_deleted = {
            enabled = true,
            color = "error",
            title = "🗑️ Unité Supprimée",
            webhook_url = nil
        },
        unit_edited = {
            enabled = true,
            color = "info",
            title = "✏️ Unité Modifiée",
            webhook_url = nil
        },
        unit_code_changed = {
            enabled = true,
            color = "warning",
            title = "🔄 Code d'Unité Changé",
            webhook_url = nil
        },
        
        search_created = {
            enabled = true,
            color = "success",
            title = "🔍 Nouvelle Recherche Créée",
            webhook_url = nil
        },
        search_edited = {
            enabled = true,
            color = "info",
            title = "✏️ Recherche Modifiée",
            webhook_url = nil
        },
        search_deleted = {
            enabled = true,
            color = "error",
            title = "🗑️ Recherche Supprimée",
            webhook_url = nil
        },
        search_pinned = {
            enabled = true,
            color = "purple",
            title = "📌 Recherche Épinglée",
            webhook_url = nil
        },
        
        bracelet_created = {
            enabled = true,
            color = "success",
            title = "🔗 Nouveau Bracelet Créé",
            webhook_url = nil
        },
        bracelet_edited = {
            enabled = true,
            color = "info",
            title = "✏️ Bracelet Modifié",
            webhook_url = nil
        },
        bracelet_deleted = {
            enabled = true,
            color = "error",
            title = "🗑️ Bracelet Supprimé",
            webhook_url = nil
        },
        
        patient_created = {
            enabled = true,
            color = "success",
            title = "🏥 Nouveau Patient Créé",
            webhook_url = nil
        },
        patient_edited = {
            enabled = true,
            color = "info",
            title = "✏️ Patient Modifié",
            webhook_url = nil
        },
        patient_deleted = {
            enabled = true,
            color = "error",
            title = "🗑️ Patient Supprimé",
            webhook_url = nil
        },
        
        rapport_created = {
            enabled = true,
            color = "success",
            title = "📋 Nouveau Rapport Créé",
            webhook_url = nil
        },
        rapport_edited = {
            enabled = true,
            color = "info",
            title = "✏️ Rapport Modifié",
            webhook_url = nil
        },
        rapport_deleted = {
            enabled = true,
            color = "error",
            title = "🗑️ Rapport Supprimé",
            webhook_url = nil
        },
        
        backup_requested = {
            enabled = true,
            color = "warning",
            title = "🚨 Demande de Renfort",
            webhook_url = nil
        },
        
        alert_taken = {
            enabled = true,
            color = "success",
            title = "✅ Alerte Pris en Charge",
            webhook_url = nil
        },
        alert_refused = {
            enabled = true,
            color = "error",
            title = "❌ Alerte Refusée",
            webhook_url = nil
        },
        
        vehicle_blips_refreshed = {
            enabled = true,
            color = "info",
            title = "🔄 Blips Véhicules Réactualisés",
            webhook_url = nil
        },
        
        profile_updated = {
            enabled = true,
            color = "info",
            title = "👤 Profil Mis à Jour",
            webhook_url = nil
        },
        
        notifications_toggled = {
            enabled = true,
            color = "info",
            title = "🔔 Notifications Modifiées",
            webhook_url = nil
        }
    },
    
    include_info = {
        player_name = true,
        player_identifier = true,
        player_job = true,
        player_grade = true,
        player_badge = true,
        player_phone = true,
        timestamp = true,
        server_name = true,
        coordinates = true,
        target_player = true,
        item_details = true
    },
    
    timestamp_format = "%d/%m/%Y à %H:%M:%S",
    
    server_name = "Mon Serveur FiveM"
}

Config.UI = {
    -- Position du dispatch
    position = {
        x = 25,
        y = 25,
        width = 457
    },
    
    -- Style des notifications
    notifications = {
        max_width = 450,
        margin_bottom = 8,
        padding = 15,
        border_radius = 2,
        animation_duration = 800
    },
    
    -- Couleurs du thème
    colors = {
        primary = '#3498db',
        secondary = '#2ecc71',
        danger = '#e74c3c',
        warning = '#f39c12',
        dark = '#2c3e50',
        light = '#ecf0f1'
    }
}

-- Configuration des champs personnalisés EMS (pour usage front-end)
Config.EMS = {
    patients = {
        fields = {
            { name = 'firstName', label = 'Prénom', type = 'text', required = true },
            { name = 'lastName', label = 'Nom', type = 'text', required = true },
            { name = 'injury', label = 'Blessure', type = 'text', required = true },
            { name = 'diagnosis', label = 'Diagnostic', type = 'text', required = false },
            { name = 'treatment', label = 'Traitement', type = 'text', required = false },
            { name = 'urgency', label = 'Niveau d\'urgence', type = 'select', options = {'Faible', 'Moyen', 'Élevé'}, required = true },
            { name = 'color', label = 'Couleur', type = 'color', required = false }
        }
    },
    rapports = {
        fields = {
            { name = 'patient', label = 'Patient', type = 'text', required = true },
            { name = 'date', label = 'Date', type = 'date', required = true },
            { name = 'description', label = 'Description', type = 'textarea', required = true },
            { name = 'medic', label = 'Médecin', type = 'text', required = true },
            { name = 'color', label = 'Couleur', type = 'color', required = false }
        }
    }
}