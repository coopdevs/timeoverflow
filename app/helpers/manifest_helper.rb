# Web app manifest, so members can add the time bank to their phone's home screen
# and open it like an app. The name and colour come from the environment
# (APP_NAME, THEME_COLOR), the icons from the files present in public/.
module ManifestHelper
  MANIFEST_ICONS = [
    { src: "/icon-192.png", sizes: "192x192", purpose: "any" },
    { src: "/icon-512.png", sizes: "512x512", purpose: "any" },
    { src: "/icon-maskable-512.png", sizes: "512x512", purpose: "maskable" }
  ].freeze

  def web_app_name
    ENV.fetch("APP_NAME", "TimeOverflow")
  end

  def theme_color
    ENV.fetch("THEME_COLOR", "#165e6d")
  end

  def web_app_manifest
    {
      name: web_app_name,
      short_name: web_app_name,
      start_url: "/",
      scope: "/",
      display: "standalone",
      background_color: "#ffffff",
      theme_color: theme_color,
      icons: MANIFEST_ICONS.select { |icon| Rails.public_path.join(icon[:src].delete_prefix("/")).exist? }
                           .map { |icon| icon.merge(type: "image/png") }
    }
  end
end
