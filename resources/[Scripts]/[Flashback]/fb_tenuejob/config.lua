print("^2[fb_f5] Loading fb_tenuejob/config.lua...^0")
ConfigTenue = {}
ConfigTenue.JobOutfits = {
    ["police"] = {
        label = "Police",
        outfits = {
            {
                id = "police_patrol",
                label = "Tenue de Patrouille",
                male = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 1, texture = 0 },   -- Bras/Gants
                        { component_id = 4, drawable = 25 , texture = 1 },  -- Pantalon
                        { component_id = 6, drawable = 25, texture = 0 },  -- Chaussures
                        { component_id = 8, drawable = 58, texture = 0 },  -- T-shirt
                        { component_id = 11, drawable = 875, texture = 0 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                    }
                },
                female = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 14, texture = 0 },  -- Bras/Gants
                        { component_id = 4, drawable = 34, texture = 0 },  -- Pantalon
                        { component_id = 6, drawable = 25, texture = 0 },  -- Chaussures
                        { component_id = 7, drawable = 8, texture = 0 },   -- Accessoires
                        { component_id = 8, drawable = 35, texture = 0 },  -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 48, texture = 0 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = 45, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = -1, texture = 0 },  -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                }
            },
            {
                id = "police_ceremony",
                label = "Tenue de Cérémonie",
                male = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 1, texture = 0 },   -- Bras/Gants
                        { component_id = 4, drawable = 25 , texture = 1 },  -- Pantalon
                        { component_id = 6, drawable = 25, texture = 0 },  -- Chaussures
                        { component_id = 8, drawable = 58, texture = 0 },  -- T-shirt
                        { component_id = 11, drawable = 875, texture = 0 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = 211 , texture = 0 },  -- Chapeau
                    }
                },
                female = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 3, texture = 0 },   -- Bras/Gants
                        { component_id = 4, drawable = 6, texture = 0 },   -- Pantalon
                        { component_id = 6, drawable = 6, texture = 0 },   -- Chaussures
                        { component_id = 7, drawable = 0, texture = 0 },   -- Accessoires
                        { component_id = 8, drawable = 2, texture = 0 },   -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 7, texture = 0 },  -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = 5, texture = 0 },   -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                }
            },
            {
                id = "police_swat",
                label = "Tenue Swat",
                male = {
                    components = {
                        { component_id = 1, drawable = 35, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 1, texture = 0 },   -- Bras/Gants
                        { component_id = 0, drawable = 463, texture = 1 },  -- Pantalon
                        { component_id = 5, drawable = 146, texture = 0 },  -- Sac
                        { component_id = 6, drawable = 25, texture = 0 },  -- Chaussures
                        { component_id = 8, drawable = 15, texture = 0 },  -- T-shirt
                        { component_id = 11, drawable = 1017, texture = 0 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = 117, texture = 0 },  -- Chapeau
                    }
                },
                female = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 3, texture = 0 },   -- Bras/Gants
                        { component_id = 4, drawable = 6, texture = 0 },   -- Pantalon
                        { component_id = 6, drawable = 6, texture = 0 },   -- Chaussures
                        { component_id = 7, drawable = 0, texture = 0 },   -- Accessoires
                        { component_id = 8, drawable = 2, texture = 0 },   -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 7, texture = 0 },  -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = 5, texture = 0 },   -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                }
            }
        }
    },

    ["ambulance"] = {
        label = "Ambulancier",
        outfits = {
            {
                id = "ems_standard",
                label = "Tenue EMS Standard",
                male = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 92, texture = 0 },  -- Bras/Gants
                        { component_id = 4, drawable = 96, texture = 0 },  -- Pantalon
                        { component_id = 6, drawable = 8, texture = 0 },   -- Chaussures
                        { component_id = 7, drawable = 126, texture = 0 }, -- Accessoires
                        { component_id = 8, drawable = 15, texture = 0 },  -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 250, texture = 1 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = -1, texture = 0 },  -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                },
                female = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 109, texture = 0 }, -- Bras/Gants
                        { component_id = 4, drawable = 99, texture = 0 },  -- Pantalon
                        { component_id = 6, drawable = 8, texture = 0 },   -- Chaussures
                        { component_id = 7, drawable = 97, texture = 0 },  -- Accessoires
                        { component_id = 8, drawable = 15, texture = 0 },  -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 258, texture = 1 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = -1, texture = 0 },  -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                }
            }
        }
    },

    ["mechanic"] = {
        label = "Mécanicien",
        outfits = {
            {
                id = "mechanic_standard",
                label = "Tenue de Mécanicien",
                male = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 11, texture = 0 },  -- Bras/Gants
                        { component_id = 4, drawable = 36, texture = 0 },  -- Pantalon
                        { component_id = 6, drawable = 12, texture = 6 },  -- Chaussures
                        { component_id = 7, drawable = 0, texture = 0 },   -- Accessoires
                        { component_id = 8, drawable = 89, texture = 1 },  -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 67, texture = 6 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = -1, texture = 0 },  -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                },
                female = {
                    components = {
                        { component_id = 1, drawable = 0, texture = 0 },   -- Masque
                        { component_id = 3, drawable = 3, texture = 0 },   -- Bras/Gants
                        { component_id = 4, drawable = 37, texture = 0 },  -- Pantalon
                        { component_id = 6, drawable = 13, texture = 6 },  -- Chaussures
                        { component_id = 7, drawable = 0, texture = 0 },   -- Accessoires
                        { component_id = 8, drawable = 105, texture = 1 }, -- T-shirt
                        { component_id = 9, drawable = 0, texture = 0 },   -- Gilet pare-balles
                        { component_id = 10, drawable = 0, texture = 0 },  -- Décals
                        { component_id = 11, drawable = 74, texture = 6 }, -- Torse
                    },
                    props = {
                        { prop_id = 0, drawable = -1, texture = 0 },  -- Chapeau
                        { prop_id = 1, drawable = -1, texture = 0 },  -- Lunettes
                        { prop_id = 2, drawable = -1, texture = 0 },  -- Oreilles
                        { prop_id = 6, drawable = -1, texture = 0 },  -- Montre
                        { prop_id = 7, drawable = -1, texture = 0 },  -- Bracelet
                    }
                }
            }
        }
    }
}

ConfigTenue.Interactions = {
    markers = {
        {
            id = "lspd_vestiaire",
            job = "police",
            pos = vector3(-1054.74, -818.78, 9.95), -- Vestiaire LSPD
            marker = {
                type = 23,
                scale = vector3(1.0, 1.0, 1.0),
                color = {r = 0, g = 0, b = 255, a = 100},
                bobUpDown = false,
                faceCamera = false,
                rotate = false,
                drawDistance = 5.0
            }
        },
        {
            id = "ems_vestiaire",
            job = "ambulance", 
            pos = vector3(-347.41, -589.46, 31.77), -- Vestiaire Hôpital
            marker = {
                type = 23,
                scale = vector3(1.0, 1.0, 1.0),
                color = {r = 255, g = 0, b = 0, a = 100},
                bobUpDown = false,
                faceCamera = false,
                rotate = false,
                drawDistance = 5.0
            }
        },
        {
            id = "mechanic_vestiaire",
            job = "mechanic",
            pos = vector3(-349.54, -123.47, 38.05), -- Garage
            marker = {
                type = 23,
                scale = vector3(1.0, 1.0, 1.0),
                color = {r = 255, g = 165, b = 0, a = 100},
                bobUpDown = false,
                faceCamera = false,
                rotate = false,
                drawDistance = 5.0
            }
        }
    }
}

ConfigTenue.MenuSettings = {
    title = "Vestiaire",
    description = "Choisissez votre tenue de service",
    outfitPrice = 100,
    currency = "money"
}