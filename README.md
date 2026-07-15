# ScottRadcliffGuitar

## Description

This app is for talking about and showcasing music. Particulary guitar music. And additionally, presenting ways to either get in contact with me or follow for more.

Section

- About
- Contact
- Articles
- Home
- Music





## Stack Details

To start your Phoenix server:

  * Run `mix setup` to install and setup dependencies
  * Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Docker development

Build and start the Phoenix app and PostgreSQL:

```sh
docker compose up --build
```

Then visit [`localhost:4000`](http://localhost:4000). The project directory is mounted into
the container, so Phoenix reloads changes while the services are running. The container creates
the development database and runs pending migrations when it starts.

Run Mix commands in the app container with:

```sh
docker compose exec app mix test
```

Stop the services with `docker compose down`. To also delete the development database and other
Docker volumes, use `docker compose down --volumes`.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Learn more

  * Official website: https://www.phoenixframework.org/
  * Guides: https://hexdocs.pm/phoenix/overview.html
  * Docs: https://hexdocs.pm/phoenix
  * Forum: https://elixirforum.com/c/phoenix-forum
  * Source: https://github.com/phoenixframework/phoenix
