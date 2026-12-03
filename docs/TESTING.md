# Testing Guide

## Unit Tests

```bash
cargo test --lib
```

## Integration Tests

Integration tests require a running PostgreSQL instance:

```bash
docker compose up -d db
DATABASE_URL=postgres://stellarsend:stellarsend@localhost:5432/stellarsend_test cargo test
```

## Test Organization

- Unit tests live alongside source in each module
- Integration tests are in `tests/` directory
- Use `#[sqlx::test]` for database-dependent tests
- Mock Horizon/Soroban responses with `wiremock`

## CI

The GitHub Actions workflow runs both unit and integration tests. The integration step spins up a PostgreSQL service container automatically.
