Config = Config or {}

Config.Locale = "en"
Config.VehicleStudioCommand = "vehiclestudio"
Config.VehicleStudioAcePermission = "command"

-- Where should images be uploaded to?
-- For live servers, use a remote provider: "qbox", "fivemanage", "r2", or "s3". You will need to add credentials for your chosen provider in config/config.upload.lua.
-- "local" is mainly for localhost/development, unless you provide your own HTTPS reverse proxy.
-- Learn more: https://docs.jgscripts.com/vehicle-studio/image-uploads
Config.ImageStorageProvider = "fivemanage" -- "local", "qbox", "fivemanage", "r2", or "s3"

-- Only used when Config.ImageStorageProvider is "local".
-- Defaults to localhost for development. Change this if your server does not use port 30120.
-- Do not use a plain HTTP public IP or a *.users.cfx.re proxy.
-- Live server local storage requires your own HTTPS reverse proxy, e.g. "https://images.example.com".
Config.HttpBaseUrl = "http://localhost:30120"

-- Where should data be stored?
-- If "database" is set, oxmysql is required. THe SQL in sql/jg_vehiclestudio.sql will be ran automatically.
-- Learn more: https://docs.jgscripts.com/vehicle-studio/data-storage
Config.DataStorage = "local" -- "local" or "database"

-- GitHub repository for external vehicle datasets
Config.ExternalDatasetsRepo = "jgscripts/jg-vehiclestudio-external-datasets"
Config.ExternalDatasetsBranch = "main"

-- Batch processing upload queue for local and remote providers.
-- Uploads are always one image per request; concurrency controls how many uploads can run at once.
-- Set concurrency, maxPendingUploads, and maxAttempts to 1 for one-at-a-time uploads.
-- Set enabled to false to wait for each upload before capturing the next vehicle.
Config.ImageUploadQueue = {
  enabled = true,
  concurrency = 3,
  maxPendingUploads = 6,
  maxPendingBytes = 24 * 1024 * 1024,
  maxAttempts = 5,
  retryBaseDelayMs = 500,
  retryMaxDelayMs = 8000,
}

-- Routing bucket range used while players are actively taking vehicle photos.
-- Each photography session gets one random unused bucket from this range until the studio closes.
Config.VehicleStudioRoutingBuckets = {
  enabled = true,
  min = 5000,
  max = 5999,
}

Config.Debug = false
