# Database migrations

Prisma migrations are committed in `backend/prisma/migrations` and applied with
`prisma migrate deploy`. Never use `prisma migrate dev` against staging or
production.

## GitHub Actions and GitLab CI

The repository exposes two manual jobs/workflow steps:

1. `backend:migrate:staging` applies migrations to staging.
2. `backend:migrate:production` becomes available only after staging succeeds.

Configure these as masked and protected GitLab CI/CD variables:

- `STAGING_DATABASE_URL`
- `PRODUCTION_DATABASE_URL`

For GitHub, configure the same names as encrypted secrets in the `staging` and
`production` environments. Run **Actions → Database migrations → Run workflow**.
Protect the `production` environment with required reviewers before using it.

Protect the `staging` and `production` environments in GitLab and restrict
deployment to the approved maintainers. The pipeline never prints these values
and the URLs must not be committed to the repository.

Before a production migration, take a database backup and review the migration
SQL. `migrate deploy` applies only committed, unapplied migrations and does not
create a new migration from the schema.
