defmodule ScottRadcliffGuitar.Release do
  @moduledoc """
  Used for executing DB release tasks when run in production without Mix
  installed.
  """
  @app :scott_radcliff_guitar

  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  def bootstrap_admin do
    load_app()
    {:ok, _} = Application.ensure_all_started(:argon2_elixir)

    attrs = %{
      email: System.fetch_env!("ADMIN_EMAIL"),
      password: System.fetch_env!("ADMIN_PASSWORD")
    }

    {:ok, result, _} =
      Ecto.Migrator.with_repo(ScottRadcliffGuitar.Repo, fn _repo ->
        ScottRadcliffGuitar.Accounts.bootstrap_admin(attrs)
      end)

    case result do
      {:ok, _admin} ->
        :ok

      {:error, _changeset} ->
        raise "Administrator bootstrap failed; check ADMIN_EMAIL and ADMIN_PASSWORD"
    end
  end

  def rollback(repo, version) do
    load_app()
    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  defp load_app do
    # Many platforms require SSL when connecting to the database
    Application.ensure_all_started(:ssl)
    Application.ensure_loaded(@app)
  end
end
