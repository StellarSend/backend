# Deployment Guide

## Environment Variables

| Variable | Required | Description |
|:---------|:---------|:------------|
| DATABASE_URL | Yes | PostgreSQL connection string |
| HORIZON_URL | Yes | Stellar Horizon endpoint |
| SOROBAN_RPC_URL | Yes | Soroban RPC endpoint |
| JWT_SECRET | Yes | Secret for JWT signing |
| CORS_ORIGIN | No | Allowed origin (default: *) |
| PORT | No | Server port (default: 3001) |

## Docker

```bash
docker compose up -d
```

This starts the API server and a PostgreSQL instance. Run migrations:

```bash
docker compose exec api sqlx migrate run
```

## Production

1. Build the release binary: `cargo build --release`
2. Run migrations against the production database
3. Set all required env vars
4. Start: `./target/release/stellarsend-backend`
