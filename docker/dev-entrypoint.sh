#!/bin/sh
set -eu

mix deps.get
mix ecto.create
mix ecto.migrate
mix run priv/repo/seeds.exs

exec "$@"
