defmodule ScottRadcliffGuitar.Repo do
  use Ecto.Repo,
    otp_app: :scott_radcliff_guitar,
    adapter: Ecto.Adapters.Postgres
end
