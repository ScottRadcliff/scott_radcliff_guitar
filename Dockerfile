# Development only. Production uses Gigalixir release buildpacks.
FROM elixir:1.17.2-slim

RUN apt-get update \
  && apt-get install --yes --no-install-recommends build-essential ca-certificates git inotify-tools \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get

COPY . .

RUN chmod +x docker/dev-entrypoint.sh

EXPOSE 4000

ENTRYPOINT ["docker/dev-entrypoint.sh"]
CMD ["mix", "phx.server"]
