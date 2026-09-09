# Gigalixir Production Deployment Plan

## Recommended architecture

- Gigalixir Elixir Releases on the `gigalixir-26` stack
- Gigalixir release buildpacks rather than the development Dockerfile
- One Phoenix web replica initially
- Gigalixir Standard PostgreSQL
- Gigalixir-managed TLS
- A custom domain, provisionally `www.scottradcliffguitar.com`
- An external transactional email provider
- Manual deployment for the first release, followed by CI deployment

Current local state:

- The Gigalixir CLI is not installed.
- No Gigalixir Git remote exists.
- The repository uses the `main` branch.
- The local runtime is Elixir 1.18.1 and Erlang/OTP 26.2.5.
- Production compilation and asset generation succeed.
- The test suite currently has four stale music-page copy assertion failures.

## Phase 1: Prepare the repository

1. Fix the four failing music-controller assertions so the test suite is green.
2. Consolidate the duplicated production sections in `config/runtime.exs`.
3. Configure production startup:
   - Set `server: true` in production.
   - Continue reading `PORT` dynamically.
   - Require `PHX_HOST` instead of defaulting to `example.com`.
   - Configure `check_origin` for the custom domain and Gigalixir hostname.
   - Enable PostgreSQL SSL.
   - Enable `force_ssl: [rewrite_on: [:x_forwarded_proto]]`.
   - Mark session and remember-me cookies secure in production.
4. Configure a real Swoosh adapter and a sender address on a verified domain.
5. Generate release support with `mix phx.gen.release`, including release migration tooling.
6. Add the Gigalixir build configuration:
   - `elixir_buildpack.config`
   - `.buildpacks`
   - `assets/package.json`
   - `rel/overlays/bin/server`
   - `rel/overlays/bin/migrate`
   - `lib/scott_radcliff_guitar/release.ex`
7. Pin the runtime versions in `elixir_buildpack.config`:

   ```text
   elixir_version=1.18.1
   erlang_version=26.2.5
   ```

8. Configure the buildpacks in this order so the release buildpack controls the production command:

   ```text
   https://github.com/gigalixir/gigalixir-buildpack-elixir
   https://github.com/gigalixir/gigalixir-buildpack-phoenix-static
   https://github.com/gigalixir/gigalixir-buildpack-releases
   ```

9. Validate locally:

   ```sh
   mix format --check-formatted
   mix compile --warnings-as-errors
   mix audit
   mix test

   MIX_ENV=prod mix assets.deploy
   MIX_ENV=prod mix release
   ```

The existing Dockerfile and Compose configuration should remain explicitly development-only.

## Phase 2: Create the Gigalixir application

Recommended defaults:

- App name: `scott-radcliff-guitar`, if available
- Stack: `gigalixir-26`
- Cloud: GCP
- Region: `v2018-us-central1`

The GCP region is recommended because Gigalixir directly provisions its managed PostgreSQL there. The app name cannot be changed after creation.

Install and authenticate the CLI:

```sh
brew tap gigalixir/brew
brew install gigalixir
gigalixir login
gigalixir account
```

Create the application:

```sh
gigalixir create \
  -n scott-radcliff-guitar \
  --stack gigalixir-26 \
  --cloud gcp \
  --region v2018-us-central1
```

If the application already exists, connect this repository to it:

```sh
gigalixir git:remote scott-radcliff-guitar
```

## Phase 3: Provision PostgreSQL

Use a Standard database for production. The free database is suitable only for a temporary staging rehearsal because it has no automatic backups, permits two connections, has a 10,000-row limit, and may be removed after inactivity.

A reasonable initial Standard database is:

```sh
gigalixir pg:create --size=0.6 --version=POSTGRES_17
```

Verify the database and generated configuration:

```sh
gigalixir pg
gigalixir config
```

Gigalixir should populate `DATABASE_URL` and `POOL_SIZE`. The application must enable SSL for the Gigalixir database connection.

Approximate baseline platform cost:

- 500 MB application replica: approximately $25/month
- 0.6 GB Standard PostgreSQL: approximately $25/month
- Total: approximately $50/month, excluding the domain and email provider

Pricing should be confirmed immediately before provisioning.

## Phase 4: Configure production secrets

Gigalixir automatically creates `SECRET_KEY_BASE`. PostgreSQL provisioning supplies `DATABASE_URL` and normally `POOL_SIZE`.

Set the application-specific configuration:

```sh
gigalixir config:set \
  PHX_HOST=www.scottradcliffguitar.com \
  CONTACT_RECIPIENT=radcliffsc@gmail.com \
  SPOTIFY_URL=https://open.spotify.com/artist/... \
  YOUTUBE_URL=https://www.youtube.com/@... \
  INSTAGRAM_URL=https://www.instagram.com/...
```

Add the environment variables required by the selected email provider. Because changing configuration restarts the application, related values should be set together.

Never commit credentials to the repository or place real secret values in this document.

## Phase 5: First deployment

Commit all production preparation before deploying:

```sh
git status
git add ...
git commit -m "Prepare production deployment for Gigalixir"
git push -u gigalixir main
```

Monitor startup:

```sh
gigalixir ps
gigalixir logs
```

Add an SSH key and run migrations after the release is healthy:

```sh
gigalixir account:ssh_keys:add "$(cat ~/.ssh/id_rsa.pub)"
gigalixir ps:migrate
```

Do not run migrations automatically in the normal web process. Keeping migrations as an explicit release step makes failures and rollbacks easier to control.

## Phase 6: Bootstrap the administrator

Temporarily configure a unique generated password:

```sh
gigalixir config:set \
  ADMIN_EMAIL=radcliffsc@gmail.com \
  ADMIN_PASSWORD='generated unique password'
```

Run the seed through a dedicated release-aware bootstrap command. Verify the production login, then immediately remove the bootstrap password:

```sh
gigalixir config:unset ADMIN_PASSWORD
```

Production should not depend on `mix run`. The release preparation should provide an explicit seed or administrator-bootstrap command.

## Phase 7: Configure the domain and TLS

After the default Gigalixir hostname works, register the custom domain:

```sh
gigalixir domains:add www.scottradcliffguitar.com
```

Configure the CNAME target supplied by Gigalixir. The target must end in `.gigalixirdns.com`; it should not point to the application's `.gigalixirapp.com` hostname.

For the apex domain, either:

- Use an ALIAS or ANAME record if the DNS provider supports it, or
- Redirect `scottradcliffguitar.com` to `www.scottradcliffguitar.com`.

Gigalixir provisions and renews TLS certificates automatically. Because this application uses LiveView, `PHX_HOST` and `check_origin` must allow the intended public hostname. If the default Gigalixir hostname will remain usable, allow it explicitly as well.

## Phase 8: Launch verification

Before directing production traffic, verify:

- Home, music, articles, and contact pages
- Administrator login and logout
- Article and music creation, editing, and deletion
- Contact-message delivery
- Password-reset delivery and generated URLs
- Static CSS, JavaScript, favicon, and image assets
- LiveView WebSocket connections
- HTTP-to-HTTPS redirects
- Secure cookie attributes
- Draft articles remain private
- Database migrations are current
- Logs contain no recurring errors

Configure the following operational safeguards:

- External uptime monitoring
- Exception reporting
- A log drain or documented log-retention policy
- A database backup before significant migrations
- A tested database-restore procedure
- Rate limiting for login, password-reset, and contact endpoints

## Normal deployment runbook

```sh
git push gigalixir main
gigalixir ps
gigalixir logs
gigalixir ps:migrate
```

Run migrations only when the release includes migrations. Database migrations should be backward-compatible with the prior application release whenever possible.

## Rollback runbook

List releases:

```sh
gigalixir releases
```

Roll back one release:

```sh
gigalixir releases:rollback
```

Or roll back to a specific version:

```sh
gigalixir releases:rollback --version=VERSION
```

Rolling back the application does not reverse database migrations. A migration rollback should be a separate, deliberate operation after assessing compatibility and data-loss risk.

## Decisions required before external provisioning

Confirm these choices before creating or changing Gigalixir resources:

1. Permanent Gigalixir app name
2. Canonical domain and whether `www` or the apex domain is primary
3. GCP region
4. Account and database tier
5. Initial web replica memory
6. Transactional email provider and verified sender domain

## Recommended implementation order

1. Complete Phase 1 locally.
2. Review and commit the production preparation.
3. Confirm the six provisioning decisions.
4. Create the Gigalixir app and database.
5. Configure secrets and deploy to the default Gigalixir hostname.
6. Run migrations and bootstrap the administrator.
7. Complete staging smoke tests.
8. Add the custom domain and verify TLS.
9. Configure monitoring, backups, and the rollback runbook.
10. Route public traffic to Gigalixir.

## References

- [Gigalixir documentation](https://docs.gigalixir.com/)
- [Gigalixir release deployment](https://docs.gigalixir.com/modify-app/releases)
- [Gigalixir configuration](https://docs.gigalixir.com/config)
- [Gigalixir database management](https://docs.gigalixir.com/database)
- [Gigalixir custom domains and TLS](https://docs.gigalixir.com/domain)
- [Gigalixir deployment and rollback](https://docs.gigalixir.com/deploy)
- [Phoenix releases](https://phoenix.hexdocs.pm/releases.html)
