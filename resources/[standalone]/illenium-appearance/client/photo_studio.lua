RegisterCommand('appearancephotos', function()
    if client.getConfig() then
        lib.notify({description='Close the appearance editor before opening the studio.',type='error'})
        return
    end
    if not lib.callback.await('illenium-appearance:server:canCapturePhotos', false) then
        lib.notify({description='Missing developer permission: command.shotmaker',type='error'})
        return
    end
    if GetResourceState('uz_AutoShot') ~= 'started' then
        lib.notify({description='Start screenshot-basic and uz_AutoShot first.',type='error'})
        return
    end
    lib.registerContext({id='appearance_photo_studio',title='Appearance photo studio',options={
        {title='Automatisk opptak / fortsett',description='Hopper over lagrede bilder. Del arbeidet mellom spillere ved å velge ulike grupper.',icon='play',onSelect=function()
            local result=lib.inputDialog('Automatiske bilder',{{type='select',label='Arbeidsgruppe',required=true,default='all',options={
                {value='all',label='Hele biblioteket'},
                {value='clothes',label='Klær, hår og masker'},
                {value='props',label='Tilbehør: hatter, briller, klokker osv.'},
                {value='overlays',label='Overlays: bryn, skjegg, sminke osv.'},
                {value='eyes',label='Øyefarger'},
                {value='tattoos',label='Originale tatoveringsmotiver'}
            }}})
            if result then
                local started=exports.uz_AutoShot:captureAppearanceAutomatic(result[1],Config.Tattoos)
                if not started then lib.notify({description='Avslutt det pågående studioarbeidet først.',type='error'}) end
            end
        end},
        {title='Capture reference samples',description='14 images: hair, mask, top, shoes, gloves, glasses and eyebrows for both models. Replaces these sample images only.',icon='camera',onSelect=function()
            exports.uz_AutoShot:captureAppearanceSamples()
        end},
        {title='Clothing, accessories, hair & overlays',description='Frame and capture any category. Includes every texture.',icon='camera',onSelect=function() ExecuteCommand('shotmaker') end},
        {title='Capture the full clothing library',description='Both male and female models. Every drawable and texture. This can take hours.',icon='shirt',onSelect=function()
            local answer=lib.alertDialog({header='Capture full library?',content='This captures all clothing and accessories for both genders. Existing images with matching names are replaced. Use /appearancephotosstop to cancel.',centered=true,cancel=true})
            if answer=='confirm' then exports.uz_AutoShot:captureAppearanceLibrary() end
        end},
        {title='Capture eye colors',description='Close-up images of the actual eye colors and lenses for both models.',icon='eye',onSelect=function()
            exports.uz_AutoShot:captureAppearanceEyes()
        end},
        {title='Capture original tattoo artwork',description='Renders mapped GTA textures directly, without a body or watermark. Reports missing texture mappings in F8.',icon='pen',onSelect=function()
            exports.uz_AutoShot:captureAppearanceTattooArt(Config.Tattoos)
        end},
        {title='Review / retake clothing images',description='Inspect the result and recapture selected items.',icon='images',onSelect=function() ExecuteCommand('wardrobe') end}
    }})
    lib.showContext('appearance_photo_studio')
end, false)
