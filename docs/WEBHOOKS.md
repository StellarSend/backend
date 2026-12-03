# Webhook Events

StellarSend can deliver event notifications to registered webhook URLs.

## Event Types

| Event | Trigger | Payload |
|:------|:--------|:--------|
| `payment.sent` | Payment confirmed on-chain | `{id, from, to, amount, token, tx_hash}` |
| `payment.received` | Incoming payment detected | `{id, from, to, amount, token, tx_hash}` |
| `escrow.created` | New escrow locked | `{id, depositor, beneficiary, amount, unlock_at}` |
| `escrow.released` | Escrow funds released | `{id, released_by, tx_hash}` |
| `subscription.executed` | Recurring payment fired | `{id, payer, recipient, amount, execution_count}` |

## Delivery

- POST request with JSON body and `X-Webhook-Signature` header
- HMAC-SHA256 signature using the webhook secret
- Retries: 3 attempts with exponential backoff (1s, 5s, 25s)
- Events older than 7 days are not retried

## Registration

```
POST /api/webhooks
{
  "url": "https://example.com/hook",
  "events": ["payment.sent", "escrow.released"],
  "secret": "your-signing-secret"
}
```
