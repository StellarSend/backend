# API Error Codes

All error responses follow this format:

```json
{
  "error": "ERROR_CODE",
  "message": "Human-readable description",
  "status": 400
}
```

## Error Codes

| Code | HTTP | Description |
|:-----|:-----|:------------|
| INVALID_ADDRESS | 400 | Malformed Stellar address |
| INVALID_AMOUNT | 400 | Amount is zero, negative, or non-numeric |
| INVALID_TOKEN | 400 | Unsupported or unknown asset |
| INSUFFICIENT_BALANCE | 400 | Sender cannot cover amount + fee |
| UNAUTHORIZED | 401 | Missing or invalid JWT |
| TOKEN_EXPIRED | 401 | JWT has expired |
| NOT_FOUND | 404 | Resource does not exist |
| RATE_LIMITED | 429 | Too many requests |
| HORIZON_UNAVAILABLE | 503 | Cannot reach Stellar Horizon |
| SOROBAN_UNAVAILABLE | 503 | Cannot reach Soroban RPC |
| INTERNAL_ERROR | 500 | Unexpected server error |
