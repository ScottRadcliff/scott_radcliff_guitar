# ScottRadcliffGuitar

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

### Administrator login

The development container creates one confirmed administrator when it starts:

```text
Email: radcliffsc@gmail.com
Password: radcliffsc@gmail.com
```

This intentionally weak password is for local development only. Override the initial credentials
before the administrator is first created:

```sh
ADMIN_EMAIL='radcliffsc@gmail.com' \
ADMIN_PASSWORD='a long unique password' \
docker compose up --build
```

For local development without Docker, first ensure PostgreSQL is running and the database has been
created and migrated. Then bootstrap the account with:

```sh
ADMIN_PASSWORD='a long unique password' mix run priv/repo/seeds.exs
```

Seeds are idempotent and do not reset an existing administrator's password, so changing these
environment variables after the account exists has no effect. Change an existing password through
`/users/settings`.

### Contact form and social links

Contact submissions are delivered to `radcliffsc@gmail.com` by default. In development, messages
are stored by Swoosh and can be viewed at [`localhost:4000/dev/mailbox`](http://localhost:4000/dev/mailbox).

Set the recipient and profile URLs when starting Docker to replace the development defaults:

```sh
CONTACT_RECIPIENT='radcliffsc@gmail.com' \
SPOTIFY_URL='https://open.spotify.com/artist/1Gwp1Dx34RR9WRPZP0rEqB' \
SOUNDCLOUD_URL='https://soundcloud.com/scott-radcliff' \
YOUTUBE_URL='https://www.youtube.com/@your-channel' \
INSTAGRAM_URL='https://www.instagram.com/your-profile' \
docker compose up --build
```

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Learn more

  * Official website: https://www.phoenixframework.org/
  * Guides: https://hexdocs.pm/phoenix/overview.html
  * Docs: https://hexdocs.pm/phoenix
  * Forum: https://elixirforum.com/c/phoenix-forum
  * Source: https://github.com/phoenixframework/phoenix
