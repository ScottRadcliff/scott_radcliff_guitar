defmodule ScottRadcliffGuitar.RateLimiter do
  @moduledoc """
  Bounded, in-memory fixed-window limits for the initial single-replica deployment.
  Limits reset on restart and are not shared between replicas.
  """
  use GenServer

  @cleanup_interval 60_000
  @max_keys 10_000

  def start_link(opts) do
    GenServer.start_link(__MODULE__, %{}, name: Keyword.get(opts, :name, __MODULE__))
  end

  def check(key, limit, window_ms, server \\ __MODULE__) do
    GenServer.call(server, {:check, key, limit, window_ms})
  end

  # Hash user input so email addresses are not retained in the limiter's state.
  def email_key(action, email) when is_binary(email) do
    {action, :crypto.hash(:sha256, email |> String.trim() |> String.downcase())}
  end

  @impl true
  def init(state) do
    Process.send_after(self(), :cleanup, @cleanup_interval)
    {:ok, state}
  end

  @impl true
  def handle_call({:check, key, limit, window_ms}, _from, state) do
    now = System.monotonic_time(:millisecond)

    case Map.get(state, key) do
      {count, expires} when expires > now and count >= limit ->
        {:reply, {:error, max(1, ceil((expires - now) / 1000))}, state}

      {count, expires} when expires > now ->
        {:reply, :ok, Map.put(state, key, {count + 1, expires})}

      _ ->
        if map_size(state) < @max_keys or Map.has_key?(state, key) do
          {:reply, :ok, Map.put(state, key, {1, now + window_ms})}
        else
          {:reply, {:error, 60}, state}
        end
    end
  end

  @impl true
  def handle_info(:cleanup, state) do
    now = System.monotonic_time(:millisecond)
    state = Map.reject(state, fn {_key, {_count, expires}} -> expires <= now end)
    Process.send_after(self(), :cleanup, @cleanup_interval)
    {:noreply, state}
  end
end
