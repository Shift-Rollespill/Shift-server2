-- Bare dev, som shift_perflab.
if not GetConvar('sv_projectName', ''):find('DEV', 1, true) then return end

-- /canary <ms per bilde> [raf]: Lua-løkke som bruker <ms> hvert bilde hos alle klienter,
-- og (med raf) en NUI-side som tegner hvert bilde. /canary 0 slår alt av.
lib.addCommand('canary', {
    help = 'perflab-kanarifugl: kjent kostnad per bilde (bare dev)',
    params = {
        { name = 'ms', type = 'number', help = 'ms CPU per bilde (0 = av)' },
        { name = 'raf', type = 'string', help = 'raf = NUI-side som tegner hvert bilde', optional = true },
    },
    restricted = 'group.admin',
}, function(_, args)
    GlobalState.canaryMs = math.max(0, math.min(args.ms or 0, 20))
    GlobalState.canaryRaf = args.raf == 'raf'
    print(('[perf_canary] %.2f ms per bilde, NUI-rAF %s'):format(GlobalState.canaryMs, GlobalState.canaryRaf and 'på' or 'av'))
end)
