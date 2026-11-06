Config = Config or {}

-- Stores server-only upload provider credentials and storage settings.
-- For live servers, use a remote provider and put its credentials in this file.
-- Keep this file private; never commit real API keys to a public repository.
-- Learn more: https://docs.jgscripts.com/vehicle-studio/image-uploads

Config.ImageStorageProviders = {
  -- Remote provider. Good for live servers.
  -- https://docs.jgscripts.com/vehicle-studio/image-uploads/aws-s3
  s3 = {
    bucket = "",
    region = "eu-west-2",
    accessKeyId = "",
    secretAccessKey = "",
    sessionToken = "",
    endpoint = "",
    publicUrl = "",
    prefix = "vehicle-studio",
    acl = nil,
    forcePathStyle = false,
  },

  -- Remote provider. Good for live servers.
  -- https://docs.jgscripts.com/vehicle-studio/image-uploads/cloudflare-r2
  r2 = {
    accountId = "",
    bucket = "",
    accessKeyId = "",
    secretAccessKey = "",
    endpoint = "",
    publicUrl = "",
    prefix = "vehicle-studio",
    region = "auto",
    forcePathStyle = true,
  },

  -- Remote provider. Good for live servers.
  -- https://docs.jgscripts.com/vehicle-studio/image-uploads/fivemanage
  fivemanage = {
    apiKey = "VLUyBHqio286tzJNjMZwml3aJVAtocre",
    presignedEndpoint = "https://api.fivemanage.com/api/v3/file/presigned-url",
    path = "vehicle-studio",
    metadata = "",
    retentionExempt = false,
    presignExpires = 900,
  },

  -- Remote provider. Good for live servers.
  -- https://docs.jgscripts.com/vehicle-studio/image-uploads/qbox-cdn
  qbox = {
    apiKey = "",
    presignedEndpoint = "https://api.qbox.re/v1/file/presigned-url",
    deleteEndpoint = "https://api.qbox.re/v1/file",
    path = nil,
    presignExpires = 300,
  },
}
