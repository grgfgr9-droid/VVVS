['notepad'] = {
	label = 'Bloc-notes',
	weight = 100,
	stack = false,
	consume = 0,
	description = 'Un bloc-notes pour écrire des notes.',
	client = {
		use = function()
			print("Bloc-notes utilisé") -- Vérification console
	
			local notepadItem = exports.ox_inventory:Search('slots', 'notepad')[1]
			if not notepadItem then
				print("Aucun bloc-notes trouvé dans l'inventaire")
				return
			end
	
			local text = notepadItem.metadata and notepadItem.metadata.signed_text or ""
			print("Texte récupéré : ", text)
	
			TriggerEvent('nui:fb_notepad:open', text, false)
		end,
	},		
	metadata = {
		signed_text = nil,
		signed_at = nil
	},
},