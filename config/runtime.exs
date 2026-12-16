import Config

config :scott_radcliff_guitar,
  contact_recipient: System.get_env("CONTACT_RECIPIENT", "radcliffsc@gmail.com"),
  music_links: [
    {"Spotify",
     System.get_env("SPOTIFY_URL", "https://open.spotify.com/artist/1Gwp1Dx34RR9WRPZP0rEqB")},
    {"SoundCloud", System.get_env("SOUNDCLOUD_URL", "https://soundcloud.com/scott-radcliff")}
  ],
  social_links: [
    {"Spotify",
     System.get_env("SPOTIFY_URL", "https://open.spotify.com/artist/1Gwp1Dx34RR9WRPZP0rEqB")},
    {"YouTube", System.get_env("YOUTUBE_URL", "https://www.youtube.com")},
    {"Instagram", System.get_env("INSTAGRAM_URL", "https://www.instagram.com")}
  ]

# Release runtime configuration is evaluated before the application starts.
if System.get_env("PHX_SERVER") do
  config :scott_radcliff_guitar, ScottRadcliffGuitarWeb.Endpoint, server: true
end

config :scott_radcliff_guitar, ScottRadcliffGuitarWeb.Endpoint,
  http: [port: String.to_integer(System.get_env("PORT", "4000"))]

if config_env() == :dev do
  # Reload browser tabs when matching files change.
  config :scott_radcliff_guitar, ScottRadcliffGuitarWeb.Endpoint,
    live_reload: [
      web_console_logger: true,
      patterns: [
        # Static assets, except user uploads
        ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$",
        # Gettext translations
        ~r"priv/gettext/.*\.po$",
        # Router, Controllers, LiveViews and LiveComponents
        ~r"lib/scott_radcliff_guitar_web/router\.ex$",
        ~r"lib/scott_radcliff_guitar_web/(controllers|live|components)/.*\.(ex|heex)$"
      ]
    ]
end

if config_env() == :prod do
  render_host = System.get_env("RENDER_EXTERNAL_HOSTNAME")
  host = System.get_env("PHX_HOST") || render_host || System.fetch_env!("PHX_HOST")
  gigalixir_host = System.get_env("GIGALIXIR_HOST")

  origins =
    Enum.map(
      Enum.uniq(Enum.reject([host, gigalixir_host, render_host], &(&1 in [nil, ""]))),
      &("https://" <> &1)
    )

  config :scott_radcliff_guitar, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

  database_url = System.fetch_env!("DATABASE_URL")
  database_host = URI.parse(database_url).host || ""

  # Render's private Postgres endpoint uses a self-signed certificate.
  # Require TLS there while keeping certificate verification for other endpoints.
  database_ssl =
    if render_host && System.get_env("RENDER_POSTGRES_INTERNAL") == "true" &&
         Regex.match?(~r/^dpg-[a-z0-9-]+$/, database_host) do
      [verify: :verify_none]
    else
      true
    end

  config :scott_radcliff_guitar, ScottRadcliffGuitar.Repo,
    url: database_url,
    ssl: database_ssl,
    pool_size: String.to_integer(System.get_env("POOL_SIZE", "10")),
    socket_options: if(System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: [])

  config :scott_radcliff_guitar, ScottRadcliffGuitarWeb.Endpoint,
    server: true,
    url: [host: host, port: 443, scheme: "https"],
    check_origin: origins,
    http: [ip: {0, 0, 0, 0, 0, 0, 0, 0}],
    secret_key_base: System.fetch_env!("SECRET_KEY_BASE")

  config :scott_radcliff_guitar, ScottRadcliffGuitar.Mailer,
    adapter: Swoosh.Adapters.Resend,
    api_key: System.fetch_env!("RESEND_API_KEY")

  config :scott_radcliff_guitar,
         :mail_sender,
         {"Scott Radcliff Guitar", System.fetch_env!("MAIL_FROM")}
end
