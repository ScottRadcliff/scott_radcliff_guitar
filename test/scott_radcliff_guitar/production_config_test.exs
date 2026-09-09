defmodule ScottRadcliffGuitar.ProductionConfigTest do
  use ExUnit.Case, async: false

  @runtime Path.expand("../../config/runtime.exs", __DIR__)
  @env %{
    "PHX_HOST" => "www.example.test",
    "GIGALIXIR_HOST" => "guitar.gigalixirapp.com",
    "DATABASE_URL" => "ecto://postgres:postgres@localhost/guitar",
    "SECRET_KEY_BASE" => String.duplicate("a", 64),
    "MAIL_FROM" => "contact@example.test",
    "RESEND_API_KEY" => "test-key",
    "PORT" => "4567"
  }

  setup do
    original = Map.new(@env, fn {key, _} -> {key, System.get_env(key)} end)
    System.put_env(@env)

    on_exit(fn ->
      Enum.each(original, fn
        {key, nil} -> System.delete_env(key)
        {key, value} -> System.put_env(key, value)
      end)
    end)
  end

  test "production release uses HTTPS origins, database TLS, and the configured email provider" do
    config = Config.Reader.read!(@runtime, env: :prod)[:scott_radcliff_guitar]
    endpoint = config[ScottRadcliffGuitarWeb.Endpoint]

    assert endpoint[:server]
    assert endpoint[:http][:port] == 4567
    assert endpoint[:url] == [host: "www.example.test", port: 443, scheme: "https"]

    assert endpoint[:check_origin] == [
             "https://www.example.test",
             "https://guitar.gigalixirapp.com"
           ]

    assert config[ScottRadcliffGuitar.Repo][:ssl] == true
    assert config[ScottRadcliffGuitar.Mailer][:adapter] == Swoosh.Adapters.Resend
    assert config[:mail_sender] == {"Scott Radcliff Guitar", "contact@example.test"}
  end

  test "default Gigalixir hostname can be omitted" do
    System.delete_env("GIGALIXIR_HOST")
    config = Config.Reader.read!(@runtime, env: :prod)[:scott_radcliff_guitar]
    assert config[ScottRadcliffGuitarWeb.Endpoint][:check_origin] == ["https://www.example.test"]
  end

  test "production refuses to start without required configuration" do
    for key <- ~w(PHX_HOST DATABASE_URL SECRET_KEY_BASE MAIL_FROM RESEND_API_KEY) do
      System.delete_env(key)
      assert_raise System.EnvError, fn -> Config.Reader.read!(@runtime, env: :prod) end
      System.put_env(key, Map.fetch!(@env, key))
    end
  end
end
