# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     ScottRadcliffGuitar.Repo.insert!(%ScottRadcliffGuitar.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias ScottRadcliffGuitar.Accounts

admin_email = System.get_env("ADMIN_EMAIL", "radcliffsc@gmail.com")

case System.get_env("ADMIN_PASSWORD") do
  nil ->
    IO.puts("Skipping admin bootstrap because ADMIN_PASSWORD is not set.")

  password ->
    case Accounts.bootstrap_admin(%{email: admin_email, password: password}) do
      {:ok, admin} -> IO.puts("Administrator ready: #{admin.email}")
      {:error, changeset} -> raise "Unable to create administrator: #{inspect(changeset.errors)}"
    end
end
