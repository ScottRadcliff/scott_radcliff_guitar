defmodule ScottRadcliffGuitar.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ScottRadcliffGuitarWeb.Telemetry,
      ScottRadcliffGuitar.RateLimiter,
      ScottRadcliffGuitar.Repo,
      {DNSCluster,
       query: Application.get_env(:scott_radcliff_guitar, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ScottRadcliffGuitar.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: ScottRadcliffGuitar.Finch},
      # Start a worker by calling: ScottRadcliffGuitar.Worker.start_link(arg)
      # {ScottRadcliffGuitar.Worker, arg},
      # Start to serve requests, typically the last entry
      ScottRadcliffGuitarWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ScottRadcliffGuitar.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ScottRadcliffGuitarWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
