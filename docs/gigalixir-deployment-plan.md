# Gigalixir Production Deployment Plan

## First deployment: free-tier rehearsal

Latest deployment result: merged main commit `834c4a8` is running as healthy
release 10 at https://scottradcliff.gigalixirapp.com/ on `gigalixir-26`, with one
size-0.3 replica. The remote main branch matches that commit. Initial concurrent
pushes caused a remote reference-lock error after release creation; a serial
retry completed successfully.

Home, music, lessons, contact, login, and articles return HTTP 200. The three
content migrations through `20260120193534` have been applied. The auth migration
`20260715170912` remains pending because legacy `users` and `users_tokens` tables
already exist. There is one legacy user, zero legacy posts, and no `role` column
on users. Preserve that account and implement an explicit compatibility migration
before finishing administrator setup. Do not run all pending migrations blindly.

The deployed Repo connects successfully without changing the application's TLS
configuration. The local psql certificate failure described below did not block
the deployed connection. SSH access works with the registered local `id_rsa` key;
use `gigalixir ps:run` for release RPC so Gigalixir loads its runtime environment.
Direct `ps:ssh` RPC failed with `:noconnection`.

Fresh remote dependency resolution reports advisories for Bandit, Decimal, Ecto,
Mint, Phoenix HTML, and Plug Crypto. Review and update affected dependencies;
earlier clean local audit results are superseded by this remote build result.
Email delivery and administrator access have not been verified.

The discovery and preparation notes below are historical where they conflict
with this latest deployment result.

User decision: start free. This section supersedes the paid provisioning
recommendations below for the first deployment; those remain the later production target.

Account discovery: Gigalixir CLI 1.39.0 is installed and the saved login works.
The account tier is FREE. The user confirmed reusing `scottradcliff`, on GCP
`us-central1`, size 0.3, with zero replicas. Its release history includes deployments in December 2022 and
January 2023, plus a DATABASE_URL configuration change in March 2026. The deployed
commit is not present in this repository's local object database, so this does
not establish that the current application was previously deployed.

The `gigalixir` Git remote is now connected. The app stack has been changed from
`gigalixir-20` to `gigalixir-26`; the app remains stopped, at reported version 12.
An existing FREE database is AVAILABLE and is being preserved. `POOL_SIZE=2` is
confirmed. `PHX_HOST=scottradcliff.gigalixirapp.com` and a newly generated
`SECRET_KEY_BASE` have been configured without exposing the secret. One SSH key
is already registered; its match to a local key still needs verification.
`MAIL_FROM` and `RESEND_API_KEY` are now present, verified without printing their
values. No code has been pushed or migrated.

Database preflight is currently blocked by TLS trust: a certificate-verified,
read-only psql connection fails with `certificate verify failed` before database
authentication. The endpoint presents a certificate for
`us-central1-free-tier-barley.db.gigalixir.net`, signed by the private
`O=Gigalixir, CN=Gigalixir CA`; OpenSSL reports a self-signed certificate in the
chain. The public system trust store does not trust that CA. Obtain the database
CA certificate or its independently verified fingerprint from Gigalixir support,
then configure explicit CA trust while retaining peer and hostname verification.
Do not trust a CA merely because the unverified database connection supplied it.
The current application uses verified TLS as well, so resolve this before pushing.
After TLS works, inspect the existing schema and migration history before migrating.

1. Fix the stale music-page test assertion and lessons-template formatting. Add
   throttling for authentication and email forms before public exposure.
2. Rerun tests, dependency audits, and the production assets/release build.
3. Install and authenticate the Gigalixir CLI; inspect existing applications and
   account tier before creating anything. Keep the account on the free tier.
4. Create or connect the application and use its assigned Gigalixir hostname as
   `PHX_HOST`. Defer custom-domain changes until the rehearsal passes.
5. Create the database with `gigalixir pg:create --free`. Explicitly verify
   `POOL_SIZE=2`, `DATABASE_URL`, and the required application/email secrets.
6. Register an SSH public key and verify remote-console access on the free account.
   Use `gigalixir ps:migrate` for migrations and `/app/bin/bootstrap_admin` via
   `gigalixir ps:ssh` for bootstrap. Bootstrap now uses release RPC to reuse the
   running node's Repo pool. Do not use a separate release `eval` process while
   the free database's two connections are occupied. The getting-started guide
   supports free release deploys; database/runtime guides document remote-console
   migrations. One pricing table conflicts about SSH availability, so confirm
   access before pushing; do not upgrade merely to follow the runbook.
7. Deploy, migrate, bootstrap the administrator, remove `ADMIN_PASSWORD`, and
   verify public pages, admin edits, draft privacy, email, resets, LiveView,
   static assets, HTTPS, and cookies.

Free-tier constraints: one web instance up to size 0.5; database limited to two
connections and 10,000 rows, with no backups. Inactive databases can be destroyed,
and apps are subject to inactivity scale-down. Use replaceable rehearsal data.
Signup requires a credit card for a temporary verification hold.

Moving to Standard later requires an explicit database export/import; upgrading
the account does not automatically migrate the free database. Rehearse recovery
and enable monitoring before treating the site as production.

Current sources:

- https://docs.gigalixir.com/tiers-pricing
- https://docs.gigalixir.com/database/free-tier
- https://docs.gigalixir.com/getting-started-guide/phoenix-releases-deploy
- https://docs.gigalixir.com/database
- https://docs.gigalixir.com/runtime

Local preparation includes the music-page assertion fix, lessons formatting,
and supervised in-memory throttling for the initial single replica. Login permits
60 attempts/minute site-wide and 10 per email per 15 minutes; contact and lessons
share 10 submissions/minute; resets permit 10 requests/minute site-wide and
3 per email per 15 minutes. HTTP limits return 429 with `Retry-After`; reset
throttling retains the generic account-existence response. Counters expire,
are bounded to 10,000 keys, and reset on process restart. Site-wide limits mean
a burst can temporarily block other visitors. Revisit shared storage and trusted
client-IP handling before scaling beyond one replica.

Latest validation: 178 tests pass in Docker with an isolated test database;
formatting, compilation with warnings as errors, dependency audit, production
assets build, and release packaging pass. Older validation results below are
historical. Account connection and stack/configuration preparation are complete;
the new code has not been deployed.

## Recommended architecture

- Gigalixir Elixir Releases on the `gigalixir-26` stack
- Gigalixir release buildpacks rather than the development Dockerfile
- One Phoenix web replica initially
- Gigalixir Standard PostgreSQL
- Gigalixir-managed TLS
- A custom domain, provisionally `www.scottradcliffguitar.com`
- An external transactional email provider
- Manual deployment for the first release, followed by CI deployment

## Implementation status

Repository preparation is implemented locally:

- Corrected stale music-controller copy assertions.
- Consolidated production runtime configuration; enabled the server, HTTPS redirects,
  secure cookies, explicit origins, and PostgreSQL TLS with certificate verification.
- Added release buildpacks, pinned runtime versions, asset build entry point, migration
  tooling, and `bin/bootstrap_admin` (requires `ADMIN_EMAIL` and `ADMIN_PASSWORD`).
- Configured Resend provisionally using the existing Swoosh/Finch dependencies.
  Confirm the provider and verify the sender domain before deployment.
- Updated Mint from 1.9.3 to 1.10.0 after dependency resolution reported security advisories.
- Docker and Compose remain development-only.

Local validation completed:

- `mix format --check-formatted` and `mix compile --warnings-as-errors` passed.
- `mix audit` passed after updating Mint.
- `docker compose run --rm --entrypoint mix app test`: 170 tests, zero failures.
  Native tests were blocked by Postgres.app connection permissions.
- `MIX_ENV=prod mix assets.deploy` and `MIX_ENV=prod mix release --overwrite` passed.
- Generated release includes executable server, migration, and bootstrap scripts.

The actual Gigalixir build, managed database connection, email delivery, and live
HTTPS/cookie behavior still require staging verification.

No Gigalixir resources have been provisioned or deployed. The decisions listed below
remain required before external provisioning.

Production environment variables:

| Variable | Purpose |
| --- | --- |
| `PHX_HOST` | Required canonical hostname without scheme or path. Use the actual Gigalixir hostname for the initial deployment, then switch to the custom domain. |
| `GIGALIXIR_HOST` | Optional actual Gigalixir hostname without scheme or path; explicitly permits its LiveView origin after switching the canonical host. |
| `DATABASE_URL` | Required managed PostgreSQL connection URL. |
| `SECRET_KEY_BASE` | Required session signing secret supplied by Gigalixir. |
| `MAIL_FROM` | Required sender email address on a verified domain. |
| `RESEND_API_KEY` | Required Resend API credential; set through Gigalixir configuration. |
| `PORT`, `POOL_SIZE` | Platform values; default to 4000 and 10 respectively. |

`ssl: true` uses Postgrex certificate and hostname verification. Validate the managed
database certificate chain during the first deployment; do not disable verification
if certificate configuration needs adjustment.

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

For the provisional Resend adapter, also set `MAIL_FROM` and `RESEND_API_KEY`.
Set `GIGALIXIR_HOST` to the actual hostname assigned to the application. Because changing configuration restarts the application, related values should be set together.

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

Run the release-aware bootstrap command through a Gigalixir SSH session:

```sh
gigalixir ps:ssh
/app/bin/bootstrap_admin
exit
```

This command creates a confirmed administrator and leaves an existing account's
password unchanged. It does not run migrations. Verify the production login, then
immediately remove the bootstrap password:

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
