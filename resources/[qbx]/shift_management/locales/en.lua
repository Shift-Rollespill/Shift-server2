-- Oversatt av MC
local Translations = {
    headers = {
        ['bsm'] = 'Sjefmeny - ',
    },
    body = {
        ['manage'] = 'Administrer ansatte',
        ['managed'] = 'Se ansattelisten din',
        ['hire'] = 'Ansett ansatte',
        ['hired'] = 'Ansett nærliggende sivile',
        ['storage'] = 'Lager',
        ['storaged'] = 'Åpne lager',
        ['outfits'] = 'Klær',
        ['outfitsd'] = 'Se lagrede antrekk',
        ['money'] = 'Økonomistyring',
        ['moneyd'] = 'Sjekk bedriftens saldo',
        ['mempl'] = 'Administrer ansatte - ',
        ['mngpl'] = 'Administrer ',
        ['grade'] = 'Rang: ',
        ['fireemp'] = 'Sparke ansatt',
        ['hireemp'] = 'Ansett ansatte - ',
        ['cid'] = 'Borger-ID: ',
        ['balance'] = 'Saldo:  Kr',
        ['deposit'] = 'Innskudd',
        ['depositd'] = 'Sett inn penger på konto',
        ['withdraw'] = 'Uttak',
        ['withdrawd'] = 'Ta ut penger fra konto',
        ['depositm'] = 'Sett inn penger <br> Tilgjengelig saldo: Kr',
        ['withdrawm'] = 'Ta ut penger <br> Tilgjengelig saldo: Kr',
        ['submit'] = 'Bekreft',
        ['amount'] = 'Beløp',
        ['return'] = 'Tilbake',
        ['exit'] = 'Tilbake',
    },
    drawtext = {
        ['label'] = '[E] Åpne bedriftsstyring',
    },
    target = {
        ['label'] = 'Sjefmeny',
    },
    headersgang = {
        ['bsm'] = 'Gengstyring - ',
    },
    bodygang = {
        ['manage'] = 'Administrer gjengmedlemmer',
        ['managed'] = 'Rekrutter eller spark medlemmer',
        ['hire'] = 'Rekrutter medlemmer',
        ['hired'] = 'Ansett gjengmedlemmer',
        ['storage'] = 'Lager',
        ['storaged'] = 'Åpne gjenglager',
        ['outfits'] = 'Klær',
        ['outfitsd'] = 'Bytt klær',
        ['money'] = 'Økonomistyring',
        ['moneyd'] = 'Sjekk gjengens saldo',
        ['mempl'] = 'Administrer gjengmedlemmer - ',
        ['mngpl'] = 'Administrer ',
        ['grade'] = 'Rang: ',
        ['fireemp'] = 'Spark',
        ['hireemp'] = 'Ansett gjengmedlemmer - ',
        ['cid'] = 'Borger-ID: ',
        ['balance'] = 'Saldo:  Kr',
        ['deposit'] = 'Innskudd',
        ['depositd'] = 'Sett inn penger på konto',
        ['withdraw'] = 'Uttak',
        ['withdrawd'] = 'Ta ut penger fra konto',
        ['depositm'] = 'Sett inn penger <br> Tilgjengelig saldo: Kr',
        ['withdrawm'] = 'Ta ut penger <br> Tilgjengelig saldo: Kr',
        ['submit'] = 'Bekreft',
        ['amount'] = 'Beløp',
        ['return'] = 'Tilbake',
        ['exit'] = 'Avslutt',
    },
    drawtextgang = {
        ['label'] = '[E] Åpne gjengstyring',
    },
    targetgang = {
        ['label'] = 'Gjengmeny',
    }
}

Lang = Lang or Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
