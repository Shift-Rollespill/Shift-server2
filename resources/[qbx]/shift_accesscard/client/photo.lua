-- Tar portrett med spillets transparente tekstur. Den felles modulen håndterer tidsavbrudd.
function CapturePortraitPhoto(targetPed)
    if not targetPed or not DoesEntityExist(targetPed) then return nil end
    return exports['MugShotBase64']:GetMugShotBase64(targetPed, true)
end
