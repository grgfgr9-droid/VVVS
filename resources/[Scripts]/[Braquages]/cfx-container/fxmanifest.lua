--[[

  This file is part of gunware.

  Copyright (c) gunware - All Rights Reserved

  Unauthorized using, copying, modifying and/or distributing of this file,
  via any medium is strictly prohibited. This code is confidential.

]]

fx_version 'cerulean' 

games { 'gta5' } 

author 'GunWare'

lua54 'on'

shared_scripts 
{
    "shared/*.*", 
    "config/*.*"
}

client_scripts 
{
    "client/*.*"
}

server_scripts 
{
    "server/*.*"
}


escrow_ignore {
	"config/*.*",
    "shared/*.*", 
}