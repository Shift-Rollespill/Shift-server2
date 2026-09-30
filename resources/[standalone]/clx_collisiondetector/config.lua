Config = {}

-- General resource switch. Disable this on production when no collision scan is needed.
Config.Enabled = true

-- Admin UI settings. Access is checked server-side before opening the UI and before every scan.
Config.Ui = {
    Enabled = true,

    -- Command used by admins to open the detector UI.
    Command = {
        Enabled = true,
        Name = 'collisiondetector'
    },

    -- Admin access options. A player only needs one matching ACE permission or identifier.
    Admin = {
        AcePermissions = {
            'clx_collisiondetector.admin',
            'command.collisiondetector',
            'command.clx_collisiondetector'
        },

        Identifiers = {
            -- 'license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'
        }
    }
}

-- Resource states included in the scan. Keep this broad to match the original detector behavior.
Config.ResourceStates = {
    started = true,
    starting = true,
    stopping = true,
    stopped = true,
    uninitialized = true
}

-- Top-level resource folders that can contain streamed GTA assets or metadata files.
Config.AssetFolders = {
    'stream',
    'maps',
    'data'
}

-- GTA asset and metadata extensions checked for duplicate filenames.
Config.Extensions = {
    '.ymap',
    '.ydr',
    '.ybn',
    '.ytd',
    '.ymt',
    '.ydd',
    '.ycd',
    '.ynv',
    '.ypt',
    '.ytyp',
    '.meta'
}

-- Optional delay before a manual scan starts after pressing the UI button.
Config.ScanDelay = 0

-- Number of asset roots grouped per scan batch. Lower values spread fallback work over more ticks.
Config.RootBatchSize = 4

-- Yield after this many file entries. Lower values reduce CPU spikes but make scans take longer.
Config.YieldEveryFiles = 10

-- Yield after this many opened directories. Keep this low for large MLO packs.
Config.YieldEveryDirectories = 1

-- Yield after this many asset roots. One root is usually one resource stream/maps folder.
Config.YieldEveryRoots = 1

-- Extra wait after a scan yield. Use 0 for next tick, increase if you want an even slower scan.
Config.YieldDelay = 0

-- Minimum time between progress events sent to the admin UI.
Config.ProgressInterval = 250
