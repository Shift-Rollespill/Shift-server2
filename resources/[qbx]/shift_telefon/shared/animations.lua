-- shift_telefon - animasjonene for telefonen (samme oppsett som lb-phone).
-- Velg stil i config.lua: Config.AnimationStyle = 'default' eller 'two handed'.
-- Hver handling har open (tas fram), base (holdes) og close (legges bort), til fots og i kjøretøy.

---@alias AnimationAction "default" | "typing" | "call" | "camera"

---@class PhoneAnimationData
---@field dict string
---@field anim string
---@field flag number
---@field blendInSpeed? number
---@field blendOutSpeed? number

PhoneAnimations = {}

PhoneAnimations['default'] = {
    default = {
        onFoot = {
            open = { dict = 'cellphone@', anim = 'cellphone_text_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@', anim = 'cellphone_text_read_base', flag = 2 | 16 | 32, blendInSpeed = 1000.0 },
            close = { dict = 'cellphone@', anim = 'cellphone_text_out', flag = 16 | 32 },
        },
        inVehicle = {
            open = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_read_base', flag = 2 | 16 | 32, blendInSpeed = 1000.0 },
            close = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_out', flag = 16 | 32 },
        },
    },
    -- Mens du skriver: telefonen i begge hender og tomlene i gang. I bil holdes den som vanlig.
    typing = {
        onFoot = {
            open = { dict = 'amb@code_human_wander_texting@male@enter', anim = 'enter', flag = 2 | 16 | 32 },
            base = { dict = 'amb@code_human_wander_texting@male@base', anim = 'static', flag = 1 | 16 | 32, blendInSpeed = 8.0 },
            close = { dict = 'amb@code_human_wander_texting@male@exit', anim = 'exit', flag = 16 | 32 },
        },
        inVehicle = {
            open = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_read_base', flag = 2 | 16 | 32, blendInSpeed = 1000.0 },
            close = { dict = 'cellphone@in_car@ds', anim = 'cellphone_text_out', flag = 16 | 32 },
        },
    },
    call = {
        onFoot = {
            open = { dict = 'cellphone@', anim = 'cellphone_call_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@', anim = 'cellphone_call_listen_base', flag = 2 | 16 | 32 },
            close = { dict = 'cellphone@', anim = 'cellphone_call_out', flag = 16 | 32 },
        },
        inVehicle = {
            open = { dict = 'cellphone@in_car@ds', anim = 'cellphone_call_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@in_car@ds', anim = 'cellphone_call_listen_base', flag = 2 | 16 | 32 },
            close = { dict = 'cellphone@in_car@ds', anim = 'cellphone_call_out', flag = 16 | 32 },
        },
    },
    camera = {
        onFoot = {
            open = { dict = 'cellphone@self', anim = 'selfie_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@self', anim = 'selfie', flag = 2 | 16 | 32, blendInSpeed = 1000.0, blendOutSpeed = -1000.0 },
            close = { dict = 'cellphone@self', anim = 'selfie_out', flag = 16 | 32 },
        },
        inVehicle = {
            open = { dict = 'cellphone@self', anim = 'selfie_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@self', anim = 'selfie', flag = 2 | 16 | 32 },
            close = { dict = 'cellphone@self', anim = 'selfie_out', flag = 16 | 32 },
        },
    },
}

PhoneAnimations['two handed'] = {
    default = {
        onFoot = {
            open = { dict = 'amb@code_human_wander_texting@male@enter', anim = 'enter', flag = 2 | 16 | 32 },
            base = { dict = 'amb@code_human_wander_texting@male@base', anim = 'static', flag = 1 | 16 | 32, blendInSpeed = 8.0 },
            close = { dict = 'amb@code_human_wander_texting@male@exit', anim = 'exit', flag = 16 | 32 },
        },
        inVehicle = PhoneAnimations['default'].default.inVehicle,
    },
    typing = PhoneAnimations['default'].typing,
    call = PhoneAnimations['default'].call,
    camera = {
        onFoot = {
            open = { dict = 'cellphone@self', anim = 'selfie_in', flag = 2 | 16 | 32 },
            base = { dict = 'cellphone@self', anim = 'selfie_in', flag = 2 | 16 | 32, blendInSpeed = 1000.0, blendOutSpeed = -1000.0 },
            close = { dict = 'cellphone@self', anim = 'selfie_out', flag = 16 | 32 },
        },
        inVehicle = PhoneAnimations['default'].camera.inVehicle,
    },
}
