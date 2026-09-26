-- Skatt på alle ox_inventory-kjøp (butikkene i data/shops.lua).
-- 'rate' er andelen av hvert kjøp (kontant/bank/bedrift -- ikke andre valutaer som
-- black_money) som trekkes ut som skatt og fordeles på bedriftene under. Kunden betaler
-- samme pris som før -- skatten er ikke et påslag, den er en omfordeling av salgssummen.
return {
	enabled = true,
	rate = 0.10,

	-- Hvor skatten fordeles. 'percent' bør summere til 100 per rad -- jobbnavn må matche
	-- qbx_core sine shared/jobs.lua-nøkler. Legg til/fjern/juster fritt.
	distribution = {
		{ job = 'mechanic', percent = 10 },
		{ job = 'mechanic2', percent = 10 },
		{ job = 'cardealer', percent = 10 },
		{ job = 'cardealer3', percent = 10 },
		{ job = 'realestate', percent = 10 },
		{ job = 'lawyer', percent = 10 },
		{ job = 'bergning', percent = 10 },
		{ job = 'pizzathis', percent = 10 },
		{ job = 'kebab', percent = 10 },
		{ job = 'postman', percent = 10 },
	},
}
