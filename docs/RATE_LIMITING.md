# Rate Limiting

## Default Limits

| Endpoint Group | Rate | Window |
|:---------------|:-----|:-------|
| Auth (login/register) | 10 req | 1 min |
| Payments (send/batch) | 30 req | 1 min |
| Read (balances/history) | 60 req | 1 min |
| Public (rates/health) | 120 req | 1 min |

## Implementation

Rate limiting uses an in-memory sliding window keyed by wallet address (authenticated) or IP (unauthenticated). The `X-RateLimit-Remaining` and `X-RateLimit-Reset` headers are included in every response.

## Overrides

Set `RATE_LIMIT_MULTIPLIER` env var to scale all limits (e.g., `2.0` doubles them). For load testing, set `RATE_LIMIT_DISABLED=true` in non-production environments.
