defmodule ScottRadcliffGuitarWeb.RateLimit do
  @moduledoc "Site-wide form limits, independent of proxy headers or browser sessions."
  import Plug.Conn
  alias ScottRadcliffGuitar.RateLimiter

  def init(opts), do: opts

  def call(conn, opts) do
    server = Keyword.get(opts, :server, RateLimiter)

    result =
      case {conn.method, conn.path_info} do
        {"POST", ["users", "log_in"]} ->
          with :ok <- RateLimiter.check(:login, 60, 60_000, server) do
            email = get_in(conn.params, ["user", "email"])

            if is_binary(email),
              do: RateLimiter.check(RateLimiter.email_key(:login, email), 10, 900_000, server),
              else: :ok
          end

        {"POST", [path]} when path in ["contact", "lessons"] ->
          RateLimiter.check(:contact_forms, 10, 60_000, server)

        _ ->
          :ok
      end

    case result do
      :ok -> conn
      {:error, retry_after} -> reject(conn, retry_after)
    end
  end

  defp reject(conn, retry_after) do
    conn
    |> put_resp_header("retry-after", Integer.to_string(retry_after))
    |> put_resp_content_type("text/plain")
    |> send_resp(429, "Too many attempts. Please try again later.")
    |> halt()
  end
end
