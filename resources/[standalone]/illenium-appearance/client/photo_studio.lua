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
        {title='Clothing, accessories, hair & overlays',description='Frame and capture any category. Includes every texture.',icon='camera',onSelect=function() ExecuteCommand('shotmaker') end},
        {title='Capture the full clothing library',description='Both male and female models. Every drawable and texture. This can take hours.',icon='shirt',onSelect=function()
            local answer=lib.alertDialog({header='Capture full library?',content='This captures all clothing and accessories for both genders. Existing images with matching names are replaced. Use /appearancephotosstop to cancel.',centered=true,cancel=true})
            if answer=='confirm' then exports.uz_AutoShot:captureAppearanceLibrary() end
        end},
        {title='Capture tattoos',description='Both genders, with the tattoo shown on its body region.',icon='pen',onSelect=function()
            local input=lib.inputDialog('Tattoo photography',{{type='select',label='Body region',required=true,default='all',options={{value='all',label='All regions'},{value='ZONE_HEAD',label='Head'},{value='ZONE_TORSO',label='Torso'},{value='ZONE_LEFT_ARM',label='Left arm'},{value='ZONE_RIGHT_ARM',label='Right arm'},{value='ZONE_LEFT_LEG',label='Left leg'},{value='ZONE_RIGHT_LEG',label='Right leg'}}}})
            if input then exports.uz_AutoShot:captureAppearanceTattoos(Config.Tattoos,input[1]) end
        end},
        {title='Review / retake clothing images',description='Inspect the result and recapture selected items.',icon='images',onSelect=function() ExecuteCommand('wardrobe') end}
    }})
    lib.showContext('appearance_photo_studio')
end, false)
