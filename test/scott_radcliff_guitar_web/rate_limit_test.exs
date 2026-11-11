defmodule ScottRadcliffGuitarWeb.RateLimitTest do
  use ExUnit.Case, async: true
  import Plug.Test
  alias ScottRadcliffGuitar.RateLimiter
  alias ScottRadcliffGuitarWeb.RateLimit

  setup do
    %{server: start_supervised!({RateLimiter, name: nil})}
  end

  test "contact and lessons share a limit; reads remain available", %{server: server} do
    for _ <- 1..10 do
      refute RateLimit.call(conn(:post, "/contact", %{}), server: server).halted
    end

    for path <- ["/contact", "/lessons"] do
      blocked = RateLimit.call(conn(:post, path, %{}), server: server)
      assert blocked.status == 429
      assert blocked.halted
      assert [retry_after] = Plug.Conn.get_resp_header(blocked, "retry-after")
      assert String.to_integer(retry_after) > 0
      refute RateLimit.call(conn(:get, path), server: server).halted
    end
  end

  test "changing email cannot bypass the site-wide login limit", %{server: server} do
    for n <- 1..60 do
      request = conn(:post, "/users/log_in", %{"user" => %{"email" => "#{n}@example.com"}})
      refute RateLimit.call(request, server: server).halted
    end

    request = conn(:post, "/users/log_in", %{"user" => %{"email" => "next@example.com"}})
    assert RateLimit.call(request, server: server).status == 429
  end

  test "login email limits cannot be bypassed by changing capitalization", %{server: server} do
    for _ <- 1..10 do
      request = conn(:post, "/users/log_in", %{"user" => %{"email" => "admin@example.com"}})
      refute RateLimit.call(request, server: server).halted
    end

    request = conn(:post, "/users/log_in", %{"user" => %{"email" => " ADMIN@example.com "}})
    assert RateLimit.call(request, server: server).status == 429
  end
end
