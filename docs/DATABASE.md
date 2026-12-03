# Database Schema

## Tables

### users
| Column | Type | Notes |
|:-------|:-----|:------|
| id | UUID | Primary key |
| wallet_address | VARCHAR(56) | Stellar public key, unique |
| username | VARCHAR | Optional display name |
| created_at | TIMESTAMP | |

### payments
| Column | Type | Notes |
|:-------|:-----|:------|
| id | UUID | Primary key |
| from_address | VARCHAR(56) | Sender |
| to_address | VARCHAR(56) | Recipient |
| amount | BIGINT | Stroops |
| token | VARCHAR | Asset code |
| tx_hash | VARCHAR(64) | On-chain hash |
| status | VARCHAR | pending/confirmed/failed |
| created_at | TIMESTAMP | |

### contacts
| Column | Type | Notes |
|:-------|:-----|:------|
| id | UUID | Primary key |
| user_id | UUID | FK to users |
| name | VARCHAR | Display name |
| wallet_address | VARCHAR(56) | Contact's address |

## Migrations

Migrations live in `migrations/` and run via `sqlx migrate run`.
