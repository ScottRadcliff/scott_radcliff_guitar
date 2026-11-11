defmodule ScottRadcliffGuitar.RateLimiterTest do
  use ExUnit.Case, async: true
  alias ScottRadcliffGuitar.RateLimiter

  setup do
    %{server: start_supervised!({RateLimiter, name: nil})}
  end

  test "concurrent requests cannot exceed the allowance", %{server: server} do
    results =
      1..30
      |> Task.async_stream(fn _ -> RateLimiter.check(:test, 5, 60_000, server) end)
      |> Enum.map(fn {:ok, result} -> result end)

    assert Enum.count(results, &(&1 == :ok)) == 5
    assert Enum.count(results, &match?({:error, retry} when retry > 0, &1)) == 25
    assert :ok = RateLimiter.check(:other, 5, 60_000, server)
  end

  test "expired windows receive a new allowance", %{server: server} do
    assert :ok = RateLimiter.check(:test, 1, 0, server)
    assert :ok = RateLimiter.check(:test, 1, 60_000, server)
    assert {:error, _} = RateLimiter.check(:test, 1, 60_000, server)
  end

  test "email keys normalize whitespace and case without retaining the address" do
    key = RateLimiter.email_key(:login, " Admin@Example.com ")
    assert key == RateLimiter.email_key(:login, "admin@example.com")
    refute inspect(key) =~ "example.com"
    refute key == RateLimiter.email_key(:password_reset, "admin@example.com")
  end
end
